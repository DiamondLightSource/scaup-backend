import pytest
import responses
from sqlalchemy import select

from scaup.models.inner_db.tables import Container
from scaup.utils.database import inner_db

from ..test_utils.users import admin


@responses.activate
@pytest.mark.parametrize("mock_user", [admin], indirect=True)
def test_create(mock_user, client):
    """Should create internal container"""
    resp = client.post(
        "/shipments/1/containers",
        json={"type": "puck", "topLevelContainerId": 1, "name": "valid_name"},
    )

    assert resp.status_code == 201

    item_id = resp.json()["id"]

    assert inner_db.session.scalar(select(Container).filter(Container.id == item_id)) is not None
