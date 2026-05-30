from fastapi.testclient import TestClient

from artconnect.main import app, create_app
from artconnect.services.object_storage import InMemoryObjectStorage


def test_together_dashboard() -> None:
    client = TestClient(app)
    response = client.get("/api/together")

    assert response.status_code == 200
    payload = response.json()
    assert payload["candidates"][0]["name"] == "Анна"
    assert payload["going"][0]["title"] == "Мастер-класс по керамике"


def test_profile() -> None:
    client = TestClient(app)
    response = client.get("/api/profile")

    assert response.status_code == 200
    payload = response.json()
    assert payload["name"] == "Мария"
    assert payload["studio"]["title"] == "Мастерская Марии"


def test_gallery() -> None:
    client = TestClient(app)
    response = client.get("/api/gallery")

    assert response.status_code == 200
    assert response.json()["images"]


def auth_headers(client: TestClient) -> dict[str, str]:
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "user@example.com", "password": "Password123!"},
    )

    assert response.status_code == 200
    return {"Authorization": f"Bearer {response.json()['accessToken']}"}


def test_v1_auth_login_and_me() -> None:
    client = TestClient(app)
    headers = auth_headers(client)

    response = client.get("/api/v1/auth/me", headers=headers)

    assert response.status_code == 200
    payload = response.json()
    assert payload["nextStep"] == "main"
    assert payload["user"]["email"] == "user@example.com"


def test_v1_register_and_save_interests() -> None:
    client = TestClient(app)
    response = client.post(
        "/api/v1/auth/register",
        json={
            "email": "new-user@example.com",
            "password": "Password123!",
            "name": "Новый пользователь",
        },
    )

    assert response.status_code in {201, 409}
    if response.status_code == 409:
        return

    payload = response.json()
    headers = {"Authorization": f"Bearer {payload['accessToken']}"}
    assert payload["nextStep"] == "onboarding_interests"

    response = client.put(
        "/api/v1/users/me/interests",
        headers=headers,
        json={"interestIds": ["int_ceramics", "int_textile"]},
    )

    assert response.status_code == 200
    payload = response.json()
    assert payload["nextStep"] == "main"
    assert payload["user"]["onboardingCompleted"] is True


def test_v1_home_events_and_event_detail() -> None:
    client = TestClient(app)
    headers = auth_headers(client)

    banner_response = client.get("/api/v1/home/banners", headers=headers)

    assert banner_response.status_code == 200
    assert banner_response.json()["items"][0]["articlePath"] == "/api/v1/articles/banner_weekend"

    events_response = client.get("/api/v1/home/events", headers=headers)

    assert events_response.status_code == 200
    event_id = events_response.json()["items"][0]["id"]

    detail_response = client.get(f"/api/v1/events/{event_id}", headers=headers)

    assert detail_response.status_code == 200
    assert detail_response.json()["event"]["id"] == event_id

    banner_response = client.get("/api/v1/events/banner_weekend", headers=headers)

    assert banner_response.status_code == 200
    assert banner_response.json()["event"]["id"] == "evt_ceramics"

    article_response = client.get("/api/v1/articles/banner_weekend")

    assert article_response.status_code == 200
    assert "Топ мероприятий мая" in article_response.text


def test_v1_together_and_notifications() -> None:
    client = TestClient(app)
    headers = auth_headers(client)

    cards_response = client.get("/api/v1/together/cards", headers=headers)
    summary_response = client.get("/api/v1/notifications/summary", headers=headers)

    assert cards_response.status_code == 200
    assert cards_response.json()["items"]
    assert summary_response.status_code == 200
    assert summary_response.json()["unreadCount"] >= 0


def test_v1_profile_contacts_and_avatar_upload() -> None:
    client = TestClient(create_app(storage=InMemoryObjectStorage()))
    headers = auth_headers(client)

    profile_response = client.patch(
        "/api/v1/users/me/profile",
        headers=headers,
        json={
            "name": "Мария Обновленная",
            "tagline": "Керамика и городские мастерские",
            "about": "Ищу события на выходные.",
        },
    )
    contacts_response = client.put(
        "/api/v1/users/me/contacts",
        headers=headers,
        json={
            "contacts": [
                {"type": "telegram", "value": "@artconnect_user"},
                {"type": "website", "value": "example.com"},
            ]
        },
    )
    upload_response = client.post(
        "/api/v1/media/assets",
        headers=headers,
        data={"purpose": "avatar"},
        files={"file": ("avatar.png", b"fake-image", "image/png")},
    )

    assert profile_response.status_code == 200
    assert profile_response.json()["profile"]["name"] == "Мария Обновленная"
    assert contacts_response.status_code == 200
    assert contacts_response.json()["profile"]["contacts"][0]["url"] == (
        "https://t.me/artconnect_user"
    )
    assert upload_response.status_code == 201

    asset = upload_response.json()["asset"]
    avatar_response = client.put(
        "/api/v1/users/me/avatar",
        headers=headers,
        json={"assetId": asset["id"]},
    )
    content_response = client.get(asset["url"])

    assert avatar_response.status_code == 200
    assert avatar_response.json()["profile"]["avatarUrl"] == asset["url"]
    assert content_response.status_code == 200
    assert content_response.content == b"fake-image"
