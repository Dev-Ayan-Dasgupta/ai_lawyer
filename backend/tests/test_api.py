from collections.abc import Generator

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app import models  # noqa: F401
from app.db import Base, get_db
from app.main import app


@pytest.fixture()
def client() -> Generator[TestClient, None, None]:
    engine = create_engine(
        "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
    )
    Base.metadata.create_all(engine)
    sessions = sessionmaker(bind=engine, autoflush=False, expire_on_commit=False)

    def override_db():
        with sessions() as session:
            yield session

    app.dependency_overrides[get_db] = override_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()
    Base.metadata.drop_all(engine)
    engine.dispose()


def register(client: TestClient, firm: str, email: str) -> dict:
    response = client.post(
        "/api/v1/auth/register",
        json={
            "firm_name": firm,
            "full_name": "Aarav Sharma",
            "email": email,
            "password": "correct horse battery staple",
        },
    )
    assert response.status_code == 201
    return response.json()


def test_register_login_and_current_user(client: TestClient) -> None:
    account = register(client, "Sharma Legal", "aarav@example.com")
    assert account["user"]["role"] == "owner"
    assert account["firm"]["name"] == "Sharma Legal"

    login = client.post(
        "/api/v1/auth/login",
        json={"email": "aarav@example.com", "password": "correct horse battery staple"},
    )
    assert login.status_code == 200
    me = client.get(
        "/api/v1/auth/me", headers={"Authorization": f"Bearer {login.json()['access_token']}"}
    )
    assert me.status_code == 200
    assert me.json()["user"]["email"] == "aarav@example.com"


def test_clients_and_matters_are_firm_scoped(client: TestClient) -> None:
    first = register(client, "First Firm", "one@example.com")
    second = register(client, "Second Firm", "two@example.com")
    token_one = {"Authorization": f"Bearer {first['access_token']}"}
    token_two = {"Authorization": f"Bearer {second['access_token']}"}

    created = client.post("/api/v1/clients", headers=token_one, json={"name": "Rohan Sharma"})
    assert created.status_code == 201
    client_id = created.json()["id"]
    assert client.get("/api/v1/clients", headers=token_two).json() == []

    cross_tenant_matter = client.post(
        "/api/v1/matters",
        headers=token_two,
        json={"title": "Unauthorized case", "client_id": client_id},
    )
    assert cross_tenant_matter.status_code == 404
    assert client.get("/api/v1/matters", headers=token_two).json() == []

    own_matter = client.post(
        "/api/v1/matters",
        headers=token_one,
        json={"title": "Sharma v State", "client_id": client_id, "court": "Bombay High Court"},
    )
    assert own_matter.status_code == 201
    matter_id = own_matter.json()["id"]
    detail = client.get(f"/api/v1/matters/{matter_id}", headers=token_one)
    assert detail.status_code == 200
    assert detail.json()["client"]["name"] == "Rohan Sharma"
    assert detail.json()["court"] == "Bombay High Court"
    assert client.get(f"/api/v1/matters/{matter_id}", headers=token_two).status_code == 404


def test_member_creation_requires_owner_or_partner(client: TestClient) -> None:
    owner = register(client, "Firm", "owner@example.com")
    headers = {"Authorization": f"Bearer {owner['access_token']}"}
    response = client.post(
        "/api/v1/users",
        headers=headers,
        json={
            "full_name": "Nisha Rao",
            "email": "nisha@example.com",
            "password": "another strong password",
            "role": "associate",
        },
    )
    assert response.status_code == 201
    assert response.json()["role"] == "associate"
    assert len(client.get("/api/v1/users", headers=headers).json()) == 2


def test_flutter_web_origin_is_allowed_in_development(client: TestClient) -> None:
    response = client.options(
        "/api/v1/auth/login",
        headers={
            "Origin": "http://localhost:5001",
            "Access-Control-Request-Method": "POST",
        },
    )
    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "http://localhost:5001"
