import re

from fastapi import HTTPException, status
from lims_utils.logging import List, app_logger
from lims_utils.models import Paged, ProposalReference
from psycopg.errors import ForeignKeyViolation
from sqlalchemy import and_, func, insert, literal, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import aliased

from ..models.inner_db.tables import Container, Sample, SampleParentChild, Shipment
from ..models.samples import OptionalSample, SampleIn, SampleOut
from ..utils.config import Config
from ..utils.crud import assert_not_booked, delete_item, edit_item
from ..utils.database import inner_db
from ..utils.external import Expeye, ExternalRequest
from ..utils.generic import lowest_missing
from ..utils.session import retry_if_exists


def _get_protein(proteinId: int, token):
    upstream_compound = ExternalRequest.request(token=token, url=f"/proteins/{proteinId}")

    if upstream_compound.status_code != 200:
        app_logger.error(
            "Error from Expeye with code %i while checking macromolecule %s: %s",
            upstream_compound.status_code,
            proteinId,
            upstream_compound.text,
        )
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Invalid sample compound/protein provided",
        )

    return upstream_compound.json()


@assert_not_booked
@retry_if_exists
def create_samples(
    shipmentId: int,
    params: List[SampleIn],
    token: str,
    push_to_external_db: bool = False,
    include_suffix: bool = True,
    auto_location: bool = False,
    include_prefix: bool = True,
):
    if not params:
        return Paged(items=[], total=0, page=0, limit=0)

    # TODO: limit based on container type
    if any(p.copies and p.copies > 12 for p in params):
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Too many sample copies requested",
        )

    container_ids = {p.containerId for p in params if p.containerId is not None}
    if container_ids:
        found = set(
            inner_db.session.scalars(
                select(Container.id).filter(Container.id.in_(container_ids), Container.shipmentId == shipmentId)
            )
        )
        if container_ids - found:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Container not found",
            )

    clean_names: dict[int, str] = {}
    next_count: dict[str, int] = {}
    used_locations: dict[int, set[int]] = {}

    def get_clean_name(protein_id: int) -> str:
        if protein_id not in clean_names:
            upstream_compound = _get_protein(protein_id, token)
            name = upstream_compound["name"].replace(" ", "_")
            clean_names[protein_id] = re.sub(r"[^a-zA-Z0-9_]", "", name)
        return clean_names[protein_id]

    def get_next_count(clean_name: str) -> int:
        if clean_name not in next_count:
            last_sample = inner_db.session.scalar(
                select(Sample.name)
                .filter(Sample.shipmentId == shipmentId, Sample.name.like(clean_name + "%"))
                .order_by(Sample.id.desc())
                .limit(1)
            )
            if last_sample is None:
                next_count[clean_name] = 1
            else:
                sample_number = last_sample.split("_")[-1]
                next_count[clean_name] = int(sample_number) + 1 if sample_number.isdigit() else 1
        return next_count[clean_name]

    def get_used_locations(container_id: int) -> set[int]:
        if container_id not in used_locations:
            used_locations[container_id] = set(
                inner_db.session.scalars(select(Sample.location).filter(Sample.containerId == container_id))
            ) - {None}
        return used_locations[container_id]

    samples_json = []
    parents_for: list[list[int] | None] = []

    for p in params:
        clean_name = get_clean_name(p.proteinId)
        copies = p.copies or 1

        base_name = p.name
        if not base_name:
            base_name = clean_name
        elif include_prefix and not base_name.startswith(clean_name):
            base_name = f"{clean_name}_{base_name}"

        # ISPyB does not allow sample names longer than 45 characters, and we add a suffix of at
        # least 2 characters for duplicates
        if len(base_name) > 43:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Full name must not be longer than 43 characters: {base_name}",
            )

        sample_count = get_next_count(clean_name)
        next_count[clean_name] = sample_count + copies

        new_location = p.location
        if p.containerId is not None:
            occupied = get_used_locations(p.containerId)
            if auto_location and new_location is None:
                new_location = lowest_missing([0, *occupied])
            if new_location is not None:
                occupied.update(range(new_location, new_location + copies))

        base = {
            "shipmentId": shipmentId,
            **p.model_dump(exclude_unset=False, exclude={"copies", "parents", "location"}),
        }
        for i in range(copies):
            samples_json.append(
                {
                    **base,
                    "name": f"{base_name}_{i + sample_count}" if include_suffix else base_name,
                    "location": new_location + i if new_location is not None else None,
                }
            )
            parents_for.append(p.parents)

    if push_to_external_db:
        for sample_json in samples_json:
            ext_sample = Expeye.upsert(Config.ispyb_api.jwt, Sample(**sample_json), None)
            sample_json["externalId"] = ext_sample["externalId"]

    samples = inner_db.session.scalars(
        insert(Sample).returning(Sample).values(samples_json),
    ).all()

    parent_rows = [
        {"childId": sample.id, "parentId": parent}
        for sample, parents in zip(samples, parents_for)
        for parent in (parents or [])
    ]
    if parent_rows:
        inner_db.session.execute(insert(SampleParentChild), parent_rows)

    inner_db.session.commit()
    return Paged(items=samples, total=len(samples), page=0, limit=len(samples))


def edit_sample(sampleId: int, params: OptionalSample, token: str, auto_location: bool = False):
    if params.proteinId is not None:
        # TODO: check with eBIC if they'd like to overwrite the user provided name on protein changes
        _get_protein(params.proteinId, token)

    if auto_location and params.location is None and params.containerId is not None:
        locations = inner_db.session.scalars(select(Sample.location).filter(Sample.containerId == params.containerId))
        new_location = lowest_missing([0, *locations])

        params.location = new_location

    return edit_item(Sample, params, sampleId, token)


def get_samples(
    limit: int,
    page: int,
    proposal_reference: ProposalReference | None = None,
    shipment_id: int | None = None,
    container_id: int | None = None,
    ignore_external: bool = True,
    token: str | None = None,
    internal_only: bool = False,
    ignore_internal: bool = False,
    unassigned_only: bool = False,
):
    if shipment_id:
        query_filters = Sample.shipmentId == shipment_id
    elif proposal_reference:
        query_filters = and_(
            Shipment.proposalCode == proposal_reference.code,
            Shipment.proposalNumber == proposal_reference.number,
            Shipment.visitNumber == proposal_reference.visit_number,
        )
    elif container_id:
        query_filters = Sample.containerId == container_id
    else:
        raise Exception("Either shipment_id, container_id or proposal_reference must be set")

    ancestors = (
        select(
            SampleParentChild.childId.label("sampleId"),
            SampleParentChild.parentId.label("ancestorId"),
            literal(1).label("depth"),
        )
        .select_from(SampleParentChild)
        .join(Sample, Sample.id == SampleParentChild.childId)
        .join(Shipment, Shipment.id == Sample.shipmentId)
        .where(query_filters)
        .cte("ancestors", recursive=True)
    )

    ancestors_query = (
        select(
            ancestors.c.sampleId,
            SampleParentChild.parentId,
            ancestors.c.depth + 1,
        )
        .join(
            SampleParentChild,
            SampleParentChild.childId == ancestors.c.ancestorId,
        )
        .where(ancestors.c.depth < 10)
    )

    ancestors = ancestors.union_all(ancestors_query)

    AncestorSample = aliased(Sample)

    ranked = (
        select(
            ancestors.c.sampleId,
            AncestorSample.location.label("ancestorLocation"),
            AncestorSample.id.label("ancestorSampleId"),
            AncestorSample.containerId.label("ancestorContainerId"),
            func.row_number()
            .over(
                partition_by=ancestors.c.sampleId,
                order_by=ancestors.c.depth,
            )
            .label("rn"),
        )
        .select_from(ancestors)
        .join(AncestorSample, AncestorSample.id == ancestors.c.ancestorId)
        .where(AncestorSample.containerId.is_not(None))
        .subquery("ranked_ancestors")
    )

    closest = (
        select(
            ranked.c.sampleId,
            ranked.c.ancestorLocation,
            ranked.c.ancestorSampleId,
            ranked.c.ancestorContainerId,
        )
        .where(ranked.c.rn == 1)
        .subquery("closest_ancestor")
    )

    AncestorContainer = aliased(Container)

    query = (
        select(
            Sample,
            Shipment.name.label("parentShipmentName"),
            Container.isInternal.label("isInternal"),
            func.coalesce(Sample.location, closest.c.ancestorLocation).label("location"),
            closest.c.ancestorSampleId.label("ancestorSampleId"),
            func.coalesce(Container.id, closest.c.ancestorContainerId).label("ancestorContainerId"),
            func.coalesce(Container.name, AncestorContainer.name).label("containerName"),
        )
        .select_from(Shipment)
        .join(Sample, Sample.shipmentId == Shipment.id)
        .join(Container, Container.id == Sample.containerId, isouter=True)
        .join(closest, closest.c.sampleId == Sample.id, isouter=True)
        .join(
            AncestorContainer,
            AncestorContainer.id == closest.c.ancestorContainerId,
            isouter=True,
        )
    )

    query = query.filter(query_filters)

    if internal_only:
        query = query.filter(Container.isInternal.is_(True))

    if ignore_internal:
        query = query.filter(Container.isInternal.is_not(True))

    if unassigned_only:
        query = query.filter(Sample.containerId.is_(None))

    query = query.order_by(Container.name, Container.location, Sample.location)
    samples = inner_db.paginate(query, limit, page, slow_count=True, scalar=True)

    if ignore_external or token is None:
        return samples

    ext_shipment_id = inner_db.session.scalar(select(Shipment.externalId).filter(Shipment.id == shipment_id))

    if ext_shipment_id is None:
        return samples

    ext_samples = ExternalRequest.request(
        Config.ispyb_api.jwt,
        method="GET",
        url=f"/shipments/{ext_shipment_id}/samples?limit=100",
    )

    if ext_samples.status_code != 200:
        app_logger.warning("Expeye returned %i: %s", ext_samples.status_code, ext_samples.text)
        return samples

    validated_samples = Paged[SampleOut].model_validate(samples, from_attributes=True)

    for ext_sample in ext_samples.json()["items"]:
        if ext_sample["dataCollectionGroupId"]:
            try:
                i = next(
                    i
                    for i, sample in enumerate(validated_samples.items)
                    if sample.externalId == ext_sample["blSampleId"]
                )
                validated_samples.items[i].dataCollectionGroupId = ext_sample["dataCollectionGroupId"]
            except StopIteration:
                pass

    return validated_samples


def delete_sample(sample_id: int):
    try:
        delete_item(table=Sample, item_id=sample_id)
    except IntegrityError as e:
        if isinstance(e.__cause__, ForeignKeyViolation):
            # If a foreign key violation occurs, that's because the sample is in SampleParentChild
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Sample is linked to a different session and cannot be deleted",
            )
        raise
