from typing import List

from fastapi import HTTPException, status
from lims_utils.logging import app_logger
from lims_utils.models import ProposalReference
from sqlalchemy import and_, func, insert, select, update
from sqlalchemy.orm import aliased

from scaup.utils.external import ExternalRequest

from ..models.containers import ContainerIn, ContainerOut, OptionalContainer
from ..models.inner_db.tables import Container, Sample, Shipment
from ..utils.crud import assert_not_booked, edit_item
from ..utils.database import inner_db
from ..utils.session import retry_if_exists


@assert_not_booked
@retry_if_exists
def create_container(params: ContainerIn, token: str, shipmentId: int | None = None):
    shipment = inner_db.session.execute(select(Shipment).filter(Shipment.id == shipmentId)).scalar_one()

    if params.registeredContainer:
        code_response = ExternalRequest.request(
            token=token,
            url=f"/proposals/{shipment.proposalCode}{shipment.proposalNumber}/container-registry/{params.registeredContainer}",
        )

        if code_response.status_code == 200:
            params.registeredContainerId = code_response.json()["containerRegistryId"]
        else:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Registered container {params.registeredContainer} not found in proposal",
            )

    if not params.name:
        params.name = params.registeredContainer

    container = inner_db.session.scalar(
        insert(Container).returning(Container),
        {"shipmentId": shipmentId, **params.model_dump(exclude_unset=True)},
    )

    inner_db.session.commit()
    return container


def get_container(container_id: int):
    container = inner_db.session.scalar(select(Container).filter(Container.id == container_id))
    validated_container = ContainerOut.model_validate(container)

    # Internal containers are not in storage dewars/containers, but instead in transport containers.
    # This means that their "parent" top level sample collection is a shipment, not a storage dewar.
    if not validated_container.isInternal:
        return validated_container

    # Anchoring to parent member, to avoid one extra recursion layer
    anchor_member = (
        select(Container.parentId, Container.topLevelContainerId)
        .filter(Container.id == validated_container.parentId)
        .cte(name="anchor_member", recursive=True)
    )

    anchor_member_alias = anchor_member.alias("anchor_member_alias")
    container_alias = aliased(Container)

    anchor_member = anchor_member.union_all(
        select(container_alias.parentId, container_alias.topLevelContainerId)
        .filter(container_alias.id == anchor_member_alias.c.parentId)
        .filter(anchor_member_alias.c.topLevelContainerId.is_(None))
    )

    tlc_id = inner_db.session.scalar(
        select(anchor_member.c.topLevelContainerId).filter(anchor_member.c.topLevelContainerId.is_not(None))
    )

    validated_container.internalStorageContainer = tlc_id
    return validated_container


def get_containers(
    limit: int,
    page: int,
    is_internal: bool,
    proposal_reference: ProposalReference | None = None,
    top_level_container_id: int | None = None,
    container_type: List[str] | str | None = None,
    shipment_id: int | None = None,
    unassigned_only: bool = False,
):
    query = select(Container).join(Shipment)

    if is_internal:
        query = query.filter(Container.isInternal.is_(True))

    if container_type:
        if isinstance(container_type, str):
            container_type = [container_type]
        query = query.filter(Container.type.in_(container_type))

    if shipment_id:
        query = query.filter(Shipment.id == shipment_id)
    elif proposal_reference:
        query = query.filter(
            Shipment.proposalCode == proposal_reference.code,
            Shipment.proposalNumber == proposal_reference.number,
            Shipment.visitNumber == proposal_reference.visit_number,
        )
    elif top_level_container_id:
        query = query.filter(Container.topLevelContainerId == top_level_container_id)
    else:
        app_logger.error(
            "Nor shipment_id, top_level_container_id or proposal_reference were provided when fetching container list"
        )
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail="Internal server error")

    if unassigned_only:
        query = query.filter(and_(Container.topLevelContainerId.is_(None), Container.parentId.is_(None)))

    return inner_db.paginate(query, limit, page, slow_count=True, scalar=False)


def update_container(
    container_id: int,
    parameters: OptionalContainer,
    token: str,
):
    if parameters.shipmentId is not None:
        old_proposal = inner_db.session.scalar(
            select(func.concat(Shipment.proposalCode, Shipment.proposalNumber))
            .select_from(Container)
            .join(Shipment)
            .filter(Container.id == container_id)
        )

        new_proposal = inner_db.session.scalar(
            select(func.concat(Shipment.proposalCode, Shipment.proposalNumber)).filter(
                Shipment.id == parameters.shipmentId
            )
        )

        if old_proposal != new_proposal:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot transfer container between proposals",
            )

        # This is done because the shipment id should also be updated in samples in transfers
        # Normally we don't care about containers because they follow more of a complicated tree structure,
        # and I'd rather leave it to the client to decide whether or not to update the shipment ID
        values = {"shipmentId": parameters.shipmentId}
        inner_db.session.execute(update(Sample).filter(Sample.containerId == container_id).values(values))

    new_container = edit_item(Container, parameters, container_id, token)

    return new_container
