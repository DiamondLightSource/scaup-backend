import pytest
import responses

from scaup.utils.config import Config


@responses.activate
def test_get(client):
    """Should get tracking history"""
    resp = client.get("/shipments/311/tracking-history")

    assert resp.status_code == 200

    assert resp.json() == [
        {"timestamp": "2026-11-30T19:45:46", "description": "Processed at LEEDS-UNITED KINGDOM"},
        {"timestamp": "2026-11-30T11:33:54", "description": "Shipment picked up"},
    ]


def test_no_shipment_request(client):
    """Should return error if shipment has no shipment request"""
    resp = client.get("/shipments/2/tracking-history")

    assert resp.status_code == 404


@responses.activate
@pytest.mark.noregister
def test_failed_request_for_shipment_request(client):
    """Should return error if shipment request fails"""
    responses.get(
        f"{Config.shipping_service.backend_url}/api/shipment_requests/1829/shipments/TO_FACILITY",
        status=404,
    )

    resp = client.get("/shipments/311/tracking-history")

    assert resp.status_code == 424


@responses.activate
@pytest.mark.noregister
def test_failed_request_for_tracking(client):
    """Should return error if tracking request fails"""
    responses.get(
        f"{Config.shipping_service.backend_url}/api/shipment_requests/1829/shipments/TO_FACILITY",
        json={"shipmentId": 5648},
    )

    responses.get(
        f"{Config.shipping_service.backend_url}/api/shipments/5648/tracking",
        status=404,
    )

    resp = client.get("/shipments/311/tracking-history")

    assert resp.status_code == 424
