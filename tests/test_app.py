import pytest
from app.app import app


@pytest.fixture
def client():
    app.config["TESTING"] = True

    with app.test_client() as client:
        yield client


def test_application_startup(client):
    response = client.get("/")
    assert response.status_code == 200


def test_main_endpoint(client):
    response = client.get("/")
    data = response.get_json()

    assert response.status_code == 200
    assert data["application"] == "AutoDeploy Pro"
    assert data["status"] == "Running"


def test_health_endpoint(client):
    response = client.get("/health")
    data = response.get_json()

    assert response.status_code == 200
    assert data["status"] == "healthy"


def test_version_endpoint(client):
    response = client.get("/version")
    data = response.get_json()

    assert response.status_code == 200
    assert data["application"] == "AutoDeploy Pro"
    assert data["version"] == "1.0.0"


def test_invalid_request(client):
    response = client.get("/invalid-endpoint")

    assert response.status_code == 404
    assert response.get_json()["error"] == "Endpoint not found"
