from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Header, status
from fastapi.responses import JSONResponse

from artconnect.core.exceptions import JsonApiException, api_error
from artconnect.core.parsing import body_str
from artconnect.core.store import (
    ADMIN_TOKEN,
    EVENTS,
    MASTER_APPLICATIONS,
    MASTER_EVENTS,
    USER_NOTIFICATIONS,
    USERS,
)

router = APIRouter(prefix="/api/v1/admin", tags=["admin"])


def require_admin(x_admin_token: str | None = Header(default=None)) -> None:
    if x_admin_token != ADMIN_TOKEN:
        raise JsonApiException(
            status.HTTP_403_FORBIDDEN,
            "admin_required",
            "Требуется токен администратора.",
        )


# ── Master applications ────────────────────────────────────────────────────────

@router.get("/master-applications", dependencies=[Depends(require_admin)])
async def list_master_applications() -> dict[str, object]:
    return {"applications": list(MASTER_APPLICATIONS.values())}


@router.post(
    "/master-applications/{user_id}/approve",
    response_model=None,
    dependencies=[Depends(require_admin)],
)
async def approve_master_application(user_id: str) -> dict[str, object] | JSONResponse:
    application = next(
        (app for app in MASTER_APPLICATIONS.values() if app["userId"] == user_id),
        None,
    )
    if application is None:
        return api_error(status.HTTP_404_NOT_FOUND, "application_not_found", "Заявка не найдена.")
    if application["status"] != "pending":
        return api_error(
            status.HTTP_409_CONFLICT,
            "application_not_pending",
            "Заявка уже рассмотрена.",
        )

    application["status"] = "approved"
    application["reviewedAt"] = datetime.now(timezone.utc).isoformat()

    email = str(application["userEmail"])
    user = USERS.get(email)
    if user is not None:
        user["role"] = "master"
        user["studioTitle"] = application.get("description", "")
        user["portfolioUrl"] = application.get("portfolioUrl", "")
        user["portfolioAssetIds"] = application.get("portfolioAssetIds") or []

    USER_NOTIFICATIONS.setdefault(email, []).insert(
        0,
        {
            "id": f"ntf_master_{user_id}",
            "title": "Заявка одобрена!",
            "text": "Вы получили статус мастера. Теперь вы можете создавать мероприятия.",
            "status": "unread",
            "createdAt": datetime.now(timezone.utc).isoformat(),
            "relatedEventId": None,
            "relatedUserId": None,
        },
    )
    return {"application": application}


@router.post(
    "/master-applications/{user_id}/reject",
    response_model=None,
    dependencies=[Depends(require_admin)],
)
async def reject_master_application(
    user_id: str,
    payload: dict[str, object],
) -> dict[str, object] | JSONResponse:
    application = next(
        (app for app in MASTER_APPLICATIONS.values() if app["userId"] == user_id),
        None,
    )
    if application is None:
        return api_error(status.HTTP_404_NOT_FOUND, "application_not_found", "Заявка не найдена.")
    if application["status"] != "pending":
        return api_error(
            status.HTTP_409_CONFLICT,
            "application_not_pending",
            "Заявка уже рассмотрена.",
        )

    reason = body_str(payload, "reason")
    application["status"] = "rejected"
    application["reviewedAt"] = datetime.now(timezone.utc).isoformat()
    application["rejectionReason"] = reason

    email = str(application["userEmail"])
    USER_NOTIFICATIONS.setdefault(email, []).insert(
        0,
        {
            "id": f"ntf_master_reject_{user_id}",
            "title": "Заявка отклонена",
            "text": reason or "Ваша заявка на статус мастера была отклонена.",
            "status": "unread",
            "createdAt": datetime.now(timezone.utc).isoformat(),
            "relatedEventId": None,
            "relatedUserId": None,
        },
    )
    return {"application": application}


# ── Master events moderation ───────────────────────────────────────────────────

@router.get("/events", dependencies=[Depends(require_admin)])
async def list_pending_events() -> dict[str, object]:
    pending = [e for e in MASTER_EVENTS if e.get("status") == "pending"]
    return {"events": pending}


@router.post(
    "/events/{event_id}/approve",
    response_model=None,
    dependencies=[Depends(require_admin)],
)
async def approve_master_event(event_id: str) -> dict[str, object] | JSONResponse:
    event = next((e for e in MASTER_EVENTS if e["id"] == event_id), None)
    if event is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Мероприятие не найдено.")
    if event.get("status") != "pending":
        return api_error(
            status.HTTP_409_CONFLICT,
            "event_not_pending",
            "Мероприятие уже рассмотрено.",
        )

    event["status"] = "approved"
    event["reviewedAt"] = datetime.now(timezone.utc).isoformat()

    public_event = _build_public_event(event)
    EVENTS.append(public_event)

    email = str(event.get("authorEmail", ""))
    USER_NOTIFICATIONS.setdefault(email, []).insert(
        0,
        {
            "id": f"ntf_evt_approve_{event_id}",
            "title": "Мероприятие опубликовано",
            "text": f"«{event.get('title', 'Мероприятие')}» прошло модерацию и теперь доступно пользователям.",
            "status": "unread",
            "createdAt": datetime.now(timezone.utc).isoformat(),
            "relatedEventId": event_id,
            "relatedUserId": None,
        },
    )
    return {"event": event}


@router.post(
    "/events/{event_id}/reject",
    response_model=None,
    dependencies=[Depends(require_admin)],
)
async def reject_master_event(
    event_id: str,
    payload: dict[str, object],
) -> dict[str, object] | JSONResponse:
    event = next((e for e in MASTER_EVENTS if e["id"] == event_id), None)
    if event is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Мероприятие не найдено.")
    if event.get("status") != "pending":
        return api_error(
            status.HTTP_409_CONFLICT,
            "event_not_pending",
            "Мероприятие уже рассмотрено.",
        )

    reason = body_str(payload, "reason")
    event["status"] = "rejected"
    event["reviewedAt"] = datetime.now(timezone.utc).isoformat()
    event["rejectionReason"] = reason

    email = str(event.get("authorEmail", ""))
    USER_NOTIFICATIONS.setdefault(email, []).insert(
        0,
        {
            "id": f"ntf_evt_reject_{event_id}",
            "title": "Мероприятие отклонено",
            "text": reason or f"«{event.get('title', 'Мероприятие')}» не прошло модерацию.",
            "status": "unread",
            "createdAt": datetime.now(timezone.utc).isoformat(),
            "relatedEventId": event_id,
            "relatedUserId": None,
        },
    )
    return {"event": event}


def _build_public_event(event: dict[str, object]) -> dict[str, object]:
    from artconnect.core.store import CITIES, EVENT_CATEGORIES, INTERESTS, MEDIA_ASSETS
    from artconnect.api.v1.helpers import media_asset_url

    category_slug = str(event.get("categorySlug", ""))
    category = EVENT_CATEGORIES.get(category_slug, {"id": category_slug, "name": category_slug, "slug": category_slug})

    city_id = str(event.get("cityId", ""))
    city = next((c for c in CITIES if c["id"] == city_id), CITIES[0])

    tag_ids = event.get("tagIds") or []
    tags = [i for i in INTERESTS if str(i["id"]) in set(str(t) for t in tag_ids)]  # type: ignore[arg-type]

    image_asset_ids = event.get("imageAssetIds") or []
    image_urls = [
        media_asset_url(str(aid))
        for aid in image_asset_ids  # type: ignore[union-attr]
        if str(aid) in MEDIA_ASSETS
    ]
    image_url = image_urls[0] if image_urls else ""

    price_type = str(event.get("priceType", "free"))
    price: dict[str, object] = {"type": price_type, "currency": "RUB"}
    if price_type == "paid":
        price["amountFrom"] = event.get("priceAmount", 0)

    return {
        "id": str(event["id"]),
        "title": event.get("title", ""),
        "category": category,
        "city": city,
        "startAt": event.get("startAt", ""),
        "imageUrl": image_url,
        "images": image_urls,
        "price": price,
        "tags": tags,
        "companionsCount": 0,
        "address": event.get("address", ""),
        "description": event.get("description", ""),
        "ticketUrl": event.get("ticketUrl", ""),
        "isOnline": bool(event.get("isOnline", False)),
        "isPushkinCard": bool(event.get("isPushkinCard", False)),
    }
