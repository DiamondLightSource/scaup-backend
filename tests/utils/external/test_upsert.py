import json

import pytest
import responses
from fastapi import HTTPException

from scaup.models.inner_db.tables import Container, ContainerType
from scaup.utils.config import Config
from scaup.utils.external import Expeye

container_type = ContainerType(id="puck", name="Puck", capacity=16, externalId=3)


@responses.activate
def test_create():
    """Should create new ISPyB object and return data"""
    resp = Expeye.upsert(
        "token", Container(id=1, shipmentId=1, type="puck", requestedReturn=False, containerTypeRef=container_type), 10
    )

    # Our mock function "creates" a new item identified the parent's ID incremented by 1
    assert resp["externalId"] == 11


@responses.activate
def test_create_fail():
    """Should raise exception if item creation fails"""
    with pytest.raises(HTTPException):
        Expeye.upsert(
            "token",
            Container(id=1, shipmentId=1, type="puck", requestedReturn=False, containerTypeRef=container_type),
            1,
        )


@responses.activate
def test_patch():
    """Should patch existing item if it has external ID"""
    patch_resp = responses.patch(
        f"{Config.ispyb_api.url}/containers/20",
        json.dumps({"containerId": 20}),
    )

    Expeye.upsert(
        "token",
        Container(
            id=1, externalId=20, shipmentId=1, type="puck", requestedReturn=False, containerTypeRef=container_type
        ),
        10,
    )

    assert patch_resp.call_count == 1
