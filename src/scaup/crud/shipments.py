import time
from collections import Counter
from typing import Generator, List, Sequence

import jwt
from fastapi import HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials
from lims_utils.logging import app_logger
from sqlalchemy import func, select, update
from sqlalchemy.orm import joinedload

from ..auth import GenericUser, Permissions
from ..models.inner_db.tables import (
    AvailableTable,
    Container,
    Sample,
    Shipment,
    TopLevelContainer,
)
from ..models.samples import SublocationAssignment
from ..models.shipments import (
    ShipmentChildren,
    ShipmentDirection,
    ShipmentOut,
    ShipmentPerson,
    ShipmentTransferIn,
    StatusUpdate,
)
from ..utils.alerts import alert_dispatch, alert_transfer
from ..utils.auth import is_admin
from ..utils.config import Config
from ..utils.crud import assert_no_unassigned, assign_dcg_to_sublocation
from ..utils.database import inner_db
from ..utils.external import (
    TYPE_TO_SHIPPING_SERVICE_TYPE,
    Expeye,
    ExternalRequest,
    update_shipment_status,
)
from ..utils.query import query_result_to_object


def _get_shipment_tree(shipmentId: int):
    raw_shipment_data = (
        inner_db.session.execute(
            select(Shipment)
            .filter(Shipment.id == shipmentId)
            .options(
                joinedload(Shipment.children).joinedload(TopLevelContainer.children).joinedload(Container.children)
            )
        )
        .unique()
        .scalar_one()
    )

    return raw_shipment_data


def get_ext_tracking_history(shipmentId: int, token: str):
    shipment = inner_db.session.scalar(select(Shipment).filter(Shipment.id == shipmentId))

    if not shipment.shipmentRequest:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND,
            f"Shipment {shipmentId} not associated with a shipment request, cannot retrieve tracking history",
        )

    sr_response = ExternalRequest.request(
        token=token,
        base_url=Config.shipping_service.backend_url,
        url=f"/api/shipment_requests/{shipment.shipmentRequest}/shipments/TO_FACILITY",
    )

    if sr_response.status_code != 200:
        app_logger.error(
            f"Error while getting shipment request {shipment.shipmentRequest} from upstream: {sr_response.text}"
        )
        raise HTTPException(
            status.HTTP_424_FAILED_DEPENDENCY,
            "Failed to retrieve tracking history",
        )

    tracking_response = ExternalRequest.request(
        token=token,
        base_url=Config.shipping_service.backend_url,
        url=f"/api/shipments/{sr_response.json()['shipmentId']}/tracking",
    )

    if tracking_response.status_code != 200:
        app_logger.error(
            f"Error while getting tracking history for shipment {shipmentId} from upstream: {tracking_response.text}"
        )
        raise HTTPException(
            status.HTTP_424_FAILED_DEPENDENCY,
            "Failed to retrieve tracking history",
        )

    events = tracking_response.json()["events"] or []
    events.reverse()

    return events


def get_shipment(token: str, shipmentId: int, get_children: bool = False):
    if not get_children:
        shipment = inner_db.session.execute(select(Shipment).filter(Shipment.id == shipmentId)).scalar_one()

        shipment = update_shipment_status(shipment, token=token)

        return ShipmentChildren(
            id=shipmentId,
            name=shipment.name,
            children=[],
            data=ShipmentOut.model_validate(shipment, from_attributes=True).model_dump(mode="json"),
        )

    raw_shipment_data = _get_shipment_tree(shipmentId)

    shipment_metadata = update_shipment_status(raw_shipment_data, token)

    return ShipmentChildren(
        id=shipmentId,
        name=raw_shipment_data.name,
        children=query_result_to_object(raw_shipment_data.children),
        data=ShipmentOut.model_validate(shipment_metadata, from_attributes=True).model_dump(mode="json"),
    )


def push_shipment(shipmentId: int, token: str):
    shipment = _get_shipment_tree(shipmentId)
    session_response = ExternalRequest.request(
        token,
        url=f"/proposals/{shipment.proposalCode}{shipment.proposalNumber}/sessions/{shipment.visitNumber}",
    )

    if session_response.status_code != 200:
        session_id = None
    else:
        session_id = session_response.json()["sessionId"]

    # The existence of the session is already verified by Microauth
    assert session_id is not None, "Session should exist upstream, yet it doesn't"

    # There were other ways to do this that did not involve closures, but this seems like the
    # cleanest option that did not take a significant performance hit
    def create_all_items_in_shipment(
        parent: AvailableTable, parent_id: int | str
    ) -> Generator[dict[str, int | str], None, None]:
        """Generator that traverses a shipment (or shipment item) down to the root of the tree"""
        # Avoid calling chidless Sample instance

        created_item = Expeye.upsert(token, parent, parent_id, session_id)
        parent.externalId = created_item["externalId"]

        if not isinstance(parent, Sample):
            children = parent.samples if isinstance(parent, Container) and parent.samples else parent.children

            if children is not None:
                for item in children:
                    # Delegate issuing elements to next tree level
                    assert parent.externalId is not None, "Item is not in ISPyB"
                    yield from create_all_items_in_shipment(item, parent.externalId)
                    # Issue itself
                    yield created_item

    containerless_samples = inner_db.session.scalars(
        select(Sample).filter(Sample.shipmentId == shipmentId, Sample.containerId.is_(None))
    )

    for sample in containerless_samples:
        # There is no way of verifying orphan sample ownership in ISPyB, so we need to use SCAUP's
        # token instead to create them on behalf of SCAUP, which has permission to manipulate all samples.
        # TODO: revisit this when SCAUP creates containers, dewars and shipments for orphan samples
        Expeye.upsert(Config.ispyb_api.jwt, sample, None, session_id)

    modified_items = list(create_all_items_in_shipment(shipment, f"{shipment.proposalCode}{shipment.proposalNumber}"))

    inner_db.session.execute(update(Shipment).filter(Shipment.id == shipmentId).values({"status": "Submitted"}))

    # Save all externalId updates in a single transaction
    inner_db.session.commit()

    # TODO: decide what is returned. List of links to Expeye, maybe?
    return modified_items


def _get_item_name(item: Sample | TopLevelContainer | Container):
    """Convert internal item type to shipping service item type

    TODO: replace this with reference to the item database service (name TBD)"""
    if item.externalId is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Shipment not pushed to ISPyB")

    name = TYPE_TO_SHIPPING_SERVICE_TYPE[item.type] if item.type in TYPE_TO_SHIPPING_SERVICE_TYPE else item.type

    return name


def _get_children(
    parent: AvailableTable,
):
    item_counts: Counter[str] = Counter()

    if not isinstance(parent, Sample):
        penultimate_level = False
        children: Sequence[AvailableTable] | None = None

        if isinstance(parent, Container) and parent.samples:
            children = parent.samples
            penultimate_level = True
        else:
            children = parent.children

        if children:
            for item in children:
                item_counts[_get_item_name(item)] += 1

                if not penultimate_level:
                    item_counts.update(_get_children(item))
        elif isinstance(parent, TopLevelContainer):
            item_counts[_get_item_name(parent)] += 1

    return item_counts


@assert_no_unassigned
def build_shipment_request(shipmentId: int, token: str, push=True, user: GenericUser | None = None):
    shipment = _get_shipment_tree(shipmentId)
    proposal_reference = f"{shipment.proposalCode}{shipment.proposalNumber}"

    existing_shipment_count = inner_db.session.scalar(
        select(func.count(Shipment.id)).filter(
            Shipment.proposalCode == shipment.proposalCode,
            Shipment.proposalNumber == shipment.proposalNumber,
            Shipment.visitNumber == shipment.visitNumber,
            Shipment.shipmentRequest.is_not(None),
        )
    )

    if existing_shipment_count > (Config.db.max_shipments_per_session - 1) and not (
        user and is_admin(user.permissions)
    ):
        raise HTTPException(
            status.HTTP_403_FORBIDDEN,
            f"Only {Config.db.max_shipments_per_session} shipment requests are allowed per session. Contact"
            " staff if you require more.",
        )

    if shipment.externalId is None and push:
        # Push shipments to ISPyB first, so that all items have an externalId before
        # creating a shipment request in the shipping service
        push_shipment(shipmentId=shipmentId, token=token)

    packages: list[dict] = []
    for tlc in shipment.children:
        line_items: list[dict] = []
        for item, count in _get_children(tlc).items():
            # If item is registered in shipping service, use shorthand instead
            if item in TYPE_TO_SHIPPING_SERVICE_TYPE.values():
                line_items.append(
                    {
                        "shippable_item_type": item,
                        "quantity": count,
                    }
                )
            else:
                line_items.append(
                    {
                        "gross_weight": 0,
                        "net_weight": 0,
                        "description": item,
                        "quantity": count,
                    }
                )

        # Dewar cases do NOT include the dewar, this merely adds them to the outermost package
        if tlc.type == "dewar":
            dewar_response = ExternalRequest.request(
                token=token,
                url=f"/proposals/{proposal_reference}/dewar-registry/{tlc.code}",
            )

            if dewar_response.status_code != 200:
                app_logger.error(f"Error while getting dewar {tlc.code} from upstream: {dewar_response.text}")
                raise HTTPException(
                    status_code=status.HTTP_424_FAILED_DEPENDENCY,
                    detail="Invalid facility code provided",
                )

            serial_number = dewar_response.json()["manufacturerSerialNumber"]

            line_items.append(
                {"shippable_item_type": "CRYOGENIC_DRY_SHIPPER", "quantity": 1, "serial_number": serial_number}
            )

        if tlc.type in TYPE_TO_SHIPPING_SERVICE_TYPE:
            packages.append(
                {
                    "container_name": tlc.name,
                    "line_items": line_items,
                    "external_id": tlc.externalId,
                    "shippable_item_type": TYPE_TO_SHIPPING_SERVICE_TYPE[tlc.type],
                }
            )
        elif tlc.type != "walk-in":
            # In the future, this should not be the case, we will need to have valid dimensions
            packages.append(
                {
                    "line_items": line_items,
                    "length": 2,
                    "width": 2,
                    "height": 2,
                    "gross_weight": 2,
                    "net_weight": 2,
                    "external_id": tlc.externalId,
                    "description": tlc.type or "dewar",
                }
            )

    if not packages:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="No items to be shipped")

    jwt_token = jwt.encode(
        {
            "id": shipmentId,
            # 45 days
            "exp": int(time.time()) + 3.888e6,
            "aud": Config.shipping_service.callback_url,
        },
        Config.auth.jwt_private,
        algorithm="ES256",
    )

    built_request_body = {
        "staff_notification_email": Config.shipping_service.staff_email,
        "session_number": shipment.visitNumber,
        "proposal": proposal_reference,
        "external_id": shipment.externalId,
        "origin_url": f"{Config.frontend_url}/proposals/{shipment.proposalCode}{shipment.proposalNumber}/sessions/"
        + f"{shipment.visitNumber}/shipments/{shipment.id}/booking-and-labels",
        "packages": packages,
        "dispatch_callback_url": f"{Config.shipping_service.callback_url}/shipments/{shipmentId}"
        + f"/update-status?token={jwt_token}",
    }

    response = ExternalRequest.request(
        base_url=Config.shipping_service.backend_url,
        token=token,
        method="POST",
        url="/api/shipment_requests/",
        json=built_request_body,
    )

    if response.status_code != 201:
        app_logger.error(f"Error while pushing shipment {shipmentId} to shipping service: {response.text}")
        raise HTTPException(
            status.HTTP_424_FAILED_DEPENDENCY,
            "Failed to create shipment request in upstream shipping service",
        )

    shipment_request_id = response.json()["shipmentRequestId"]

    updated_item = inner_db.session.scalar(
        update(Shipment)
        .returning(Shipment)
        .filter_by(id=shipmentId)
        .values({"status": "Request Created", "shipmentRequest": shipment_request_id})
    )

    inner_db.session.commit()

    return updated_item


def get_shipment_request(shipmentId: int, direction: ShipmentDirection = "incoming"):
    request_id = inner_db.session.scalar(select(Shipment.shipmentRequest).filter(Shipment.id == shipmentId))

    if request_id is None:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND,
            "Shipment does not have a request assigned to it",
        )

    return f"{Config.shipping_service.frontend_url}/shipment-requests/{request_id}/{direction}"


def handle_callback(shipment_id: int, callback_body: StatusUpdate):
    columns: dict[str, str | None] = {
        "status": callback_body.status if callback_body.status != "CREATED" else "Pickup Cancelled"
    }

    updated_shipment = inner_db.session.scalar(
        update(Shipment).returning(Shipment).filter_by(id=shipment_id).values(columns)
    )

    if callback_body.journey_type == "FROM_FACILITY":
        alert_dispatch(shipment=updated_shipment)

    inner_db.session.commit()

    return updated_shipment


def assign_dcg_to_sublocation_in_shipment(shipment_id: int, parameters: List[SublocationAssignment]):
    for s_assignment in parameters:
        ext_id = inner_db.session.scalar(
            select(Sample.externalId).filter(
                Sample.shipmentId == shipment_id,
                Sample.subLocation == s_assignment.subLocation,
            )
        )

        assign_dcg_to_sublocation(ext_id, s_assignment)


def _get_contact(contact: str | int | None):
    if not contact:
        return None

    resp = ExternalRequest.request(
        token=Config.ispyb_api.jwt,
        url=f"/persons/{contact}",
    )

    if resp.status_code == 404:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"{contact} is not a valid contact in ISPyB",
        )

    if resp.status_code != 200:
        app_logger.error(f"Error while getting contact {contact} from upstream: {resp.text}")
        raise HTTPException(
            status_code=status.HTTP_424_FAILED_DEPENDENCY,
            detail="Failed to retrieve contact from ISPyB",
        )

    return ShipmentPerson.model_validate(resp.json())


def transfer_shipment(shipment_id: int, parameters: ShipmentTransferIn, token: HTTPAuthorizationCredentials):
    shipment = inner_db.session.scalar(select(Shipment).filter(Shipment.id == shipment_id))

    if not shipment.children or len(shipment.children) == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Shipment {shipment.id} has no children, cannot send transfer email",
        )

    # This is because if we check the shipment object later, the visit number will have been updated,
    # as it points to a reference to the object, and that reference gets updated by SQLAlchemy when
    # we update the database.
    old_visit = f"{shipment.proposalCode}{shipment.proposalNumber}-{shipment.visitNumber}"

    if parameters.newSession is not None:
        Permissions.session(f"{shipment.proposalCode}{shipment.proposalNumber}", parameters.newSession, token)

    past_local_contact = _get_contact(parameters.pastLocalContact)
    next_local_contact = _get_contact(parameters.nextLocalContact)
    lab_contact = _get_contact(parameters.labContact)

    next_shipment = inner_db.session.scalar(
        update(Shipment)
        .returning(Shipment)
        .filter(Shipment.id == shipment_id)
        .values(
            {
                "visitNumber": parameters.newSession,
            }
        )
    )

    new_session_id: int | None = None

    if parameters.newSession is not None:
        session_response = ExternalRequest.request(
            token=token.credentials,
            url=f"/proposals/{shipment.proposalCode}{shipment.proposalNumber}/sessions/{parameters.newSession}",
        )

        if session_response.status_code != 200:
            raise HTTPException(
                status_code=status.HTTP_424_FAILED_DEPENDENCY,
                detail=f"Session {parameters.newSession} does not exist in ISPyB",
            )

        new_session_id = session_response.json()["sessionId"]

    # Update all dewars in the shipment to point to the new session
    for dewar in shipment.children:
        dewar_response = ExternalRequest.request(
            token=token.credentials,
            method="PATCH",
            url=f"/dewars/{dewar.externalId}",
            json={"firstExperimentId": new_session_id},
        )

        if dewar_response.status_code != 200:
            raise HTTPException(
                status_code=status.HTTP_424_FAILED_DEPENDENCY,
                detail=f"Failed to update dewar {dewar.name} in ISPyB",
            )

    new_visit = f"{next_shipment.proposalCode}{next_shipment.proposalNumber}-{next_shipment.visitNumber}"

    inner_db.session.commit()

    alert_transfer(
        shipment,
        old_visit,
        new_visit,
        past_local_contact=past_local_contact,
        next_local_contact=next_local_contact,
        lab_contact=lab_contact,
    )

    return inner_db.session.scalar(select(Shipment).filter(Shipment.id == shipment_id))
