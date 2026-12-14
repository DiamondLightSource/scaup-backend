from datetime import datetime
from typing import Any, Literal, Optional

from pydantic import BaseModel, ConfigDict, Field, model_validator

from ..utils.models import BaseExternal, IspybCompliantName

type SessionTypeName = Literal["TEM", "Aquilos", "CLEM", "Talos", "SXT", "CryoSIM", "MX"]
type ShipmentDirection = Literal["incoming", "outgoing"]


def result_to_item_data(result: dict[str, Any]):
    # Ignore private properties
    result_as_dict = {
        key: value for [key, value] in result.items() if key[0] != "_" and key not in ["id", "name", "children"]
    }

    if "details" in result and result["details"] is not None:
        result_as_dict = {**result_as_dict, **result["details"]}

    return result_as_dict


class ShipmentHistory(BaseModel):
    description: str
    timestamp: datetime


class SessionType(BaseModel):
    name: SessionTypeName
    sampleCapacity: int


class ShipmentIn(BaseModel):
    name: IspybCompliantName
    comments: Optional[str] = None
    # This is to make the API more user-friendly, the session type is stored as an ID in the database
    sessionType: SessionTypeName = Field(default="TEM", description="Session type for the shipment")


class ShipmentOut(BaseModel):
    id: int
    proposalCode: str
    proposalNumber: int
    visitNumber: int | None = None

    name: str
    comments: Optional[str] = None
    creationDate: Optional[datetime]
    status: Optional[str] = None
    shipmentRequest: Optional[int] = None
    lastStatusUpdate: datetime
    externalId: int | None = None
    sessionType: SessionType


class GenericItemData(BaseModel):
    type: str

    @model_validator(mode="before")
    @classmethod
    def coerce_extra_into_data(cls, data: Any):
        return result_to_item_data(data)

    model_config = ConfigDict(from_attributes=True, arbitrary_types_allowed=True, extra="allow")


class GenericItem(BaseModel):
    id: int
    name: str
    data: GenericItemData
    children: Optional[list["GenericItem"]] = None


class ShipmentChildren(BaseModel):
    id: int
    name: str
    children: list[GenericItem]
    data: dict[str, Any]


class UnassignedItems(BaseModel):
    samples: list[GenericItem]
    gridBoxes: list[GenericItem]
    containers: list[GenericItem]

    def __bool__(self):
        return bool(self.samples) or bool(self.gridBoxes) or bool(self.containers)


class ShipmentExternal(BaseExternal):
    shippingName: str = Field(alias="name")
    creationDate: datetime


class StatusUpdate(BaseModel):
    origin_url: str
    journey_type: str | None = None
    status: str
    tracking_number: str | None = None
    pickup_confirmation_code: str | None = None
    pickup_confirmation_timestamp: datetime | None


class ShipmentTransferIn(BaseModel):
    newSession: int | None = None
    pastLocalContact: str | int | None = None
    nextLocalContact: str | int | None = None
    labContact: str | int | None = None


class ShipmentPerson(BaseModel):
    familyName: str
    givenName: str
    emailAddress: str | None = None
    phoneNumber: str | None = None
