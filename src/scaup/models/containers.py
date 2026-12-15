from typing import Any, List, Optional

from pydantic import (
    AliasChoices,
    AliasPath,
    BaseModel,
    ConfigDict,
    Field,
    field_validator,
    model_validator,
)

from ..utils.models import BaseExternal


class BaseContainer(BaseModel):
    topLevelContainerId: Optional[int] = None
    parentId: Optional[int] = None
    capacity: Optional[int] = None
    details: Optional[dict[str, Any]] = None
    location: Optional[int] = None
    requestedReturn: Optional[bool] = False
    registeredContainer: Optional[str] = None
    registeredContainerId: Optional[int] = None
    subType: Optional[str] = None
    name: Optional[str] = Field(
        default=None,
        description=(
            "Base container name. If name is not provided, the container's type followed by the container index is used"
        ),
        max_length=45,  # Because of ISPyB
    )
    comments: Optional[str] = None

    @model_validator(mode="after")
    def check_parents(self) -> "BaseContainer":
        if self.parentId is not None and self.topLevelContainerId is not None:
            raise ValueError(
                (
                    "parentId and topLevelContainerId must not be used concurrently."
                    "Containers cannot have two direct parents."
                )
            )
        return self

    @field_validator("registeredContainer", check_fields=False, mode="before")
    def empty_to_none(cls, v):
        if v == "":
            return None
        return v

    # TODO: force 'capacity' field if type is puck or grid box?
    # TODO: check capacity against container type, to see if type support given capacity


class ContainerIn(BaseContainer):
    @model_validator(mode="after")
    def check_name(self) -> "ContainerIn":
        assert self.name or self.registeredContainer, "Either name or barcode must be provided"
        return self

    type: str
    isInternal: bool = False


class OptionalContainer(BaseContainer):
    type: Optional[str] = None
    shipmentId: Optional[int] = None
    isInternal: Optional[bool] = None


class SlotOwnership(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    slot: int
    proposalCode: str
    proposalNumber: int


class ContainerOut(BaseContainer):
    shipmentId: int | None = None
    id: int = Field(validation_alias=AliasChoices("containerId", "id"))
    model_config = ConfigDict(from_attributes=True, arbitrary_types_allowed=True)
    type: str
    isInternal: bool
    internalStorageContainer: Optional[int] = Field(
        default=None,
        description=(
            "Internal storage container this container is currently in." + "Only set if this is stored in the facility"
        ),
    )

    slotOwnership: List[SlotOwnership] | None = None


class ContainerExternal(BaseExternal):
    """Inner DB to ISPyB conversion model"""

    capacity: Optional[int] = Field(
        default=None,
        validation_alias=AliasPath("containerTypeRef", "capacity"),
    )
    parentContainerId: Optional[int] = Field(
        default=None,
        validation_alias=AliasChoices(
            AliasPath("parent", "externalId"),
            "parentId",
        ),
    )
    requestedReturn: bool
    containerRegistryId: Optional[int] = Field(default=None, alias="registeredContainerId")
    code: Optional[str] = Field(default=None, alias="registeredContainer")
    containerType: str = Field(
        validation_alias=AliasPath("containerTypeRef", "name"),
    )
    containerTypeId: int | None = Field(
        default=None,
        validation_alias=AliasPath("containerTypeRef", "externalId"),
    )
    sessionId: Optional[int] = None
