from datetime import datetime, timezone
from secrets import token_urlsafe

from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import find_city, media_asset_url
from artconnect.core.exceptions import api_error
from artconnect.core.parsing import body_bool, body_str, body_str_list
from artconnect.core.store import (
    CITIES,
    EVENT_CATEGORIES,
    INTERESTS,
    MASTER_EVENTS,
    MEDIA_ASSETS,
)

router = APIRouter(prefix="/api/v1/master", tags=["master"])


def _require_master(user: dict[str, object] = Depends(require_user)) -> dict[str, object]:
    if str(user.get("role", "")) != "master":
        raise Exception  # replaced by dependency pattern below
    return user


def _master_event_payload(event: dict[str, object]) -> dict[str, object]:
    image_asset_ids = event.get("imageAssetIds") or []
    image_urls = [
        media_asset_url(str(aid))
        for aid in image_asset_ids  # type: ignore[union-attr]
        if str(aid) in MEDIA_ASSETS
    ]
    return {
        **event,
        "imageUrls": image_urls,
    }


@router.get("/events", response_model=None)
async def get_my_events(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if str(user.get("role", "")) != "master":
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "master_required",
            "Доступно только мастерам.",
        )
    user_id = str(user["id"])
    events = [e for e in MASTER_EVENTS if e.get("authorUserId") == user_id]
    return {"events": [_master_event_payload(e) for e in events]}


@router.post("/events", response_model=None, status_code=status.HTTP_201_CREATED)
async def create_master_event(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if str(user.get("role", "")) != "master":
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "master_required",
            "Создавать мероприятия могут только мастера.",
        )
    if str(user.get("status", "")) == "blocked":
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "user_blocked",
            "Заблокированный мастер не может создавать мероприятия.",
        )

    title = body_str(payload, "title")
    start_at = body_str(payload, "startAt")
    address = body_str(payload, "address")
    city_id = body_str(payload, "cityId")
    image_asset_ids = body_str_list(payload, "imageAssetIds")

    if not title:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "title_required",
            "Укажите название мероприятия.",
        )
    if not start_at:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "start_at_required",
            "Укажите дату и время мероприятия.",
        )
    try:
        datetime.fromisoformat(start_at)
    except ValueError:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_start_at",
            "Неверный формат даты. Используйте ISO 8601, например: 2026-07-01T14:00:00+03:00",
        )
    if not address:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "address_required",
            "Укажите место проведения.",
        )
    if not image_asset_ids:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "image_required",
            "Добавьте хотя бы одно изображение.",
        )

    city = find_city(city_id, CITIES) if city_id else CITIES[0]

    category_slug = body_str(payload, "categorySlug")
    if category_slug and category_slug not in EVENT_CATEGORIES:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_category",
            "Неизвестная категория мероприятия.",
        )

    tag_ids = body_str_list(payload, "tagIds")
    valid_interest_ids = {str(i["id"]) for i in INTERESTS}
    invalid_tags = [t for t in tag_ids if t not in valid_interest_ids]
    if invalid_tags:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_tags",
            "Переданы несуществующие теги.",
        )

    price_type = body_str(payload, "priceType") or "free"
    if price_type not in ("free", "paid"):
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_price_type",
            "Тип цены должен быть 'free' или 'paid'.",
        )

    event_id = f"evt_master_{token_urlsafe(8)}"
    event: dict[str, object] = {
        "id": event_id,
        "authorUserId": user["id"],
        "authorEmail": user["email"],
        "status": "pending",
        "title": title,
        "description": body_str(payload, "description"),
        "startAt": start_at,
        "address": address,
        "cityId": city["id"],
        "city": city,
        "categorySlug": category_slug or "workshop",
        "tagIds": tag_ids,
        "imageAssetIds": image_asset_ids,
        "ticketUrl": body_str(payload, "ticketUrl"),
        "priceType": price_type,
        "priceAmount": payload.get("priceAmount") if price_type == "paid" else None,
        "isPushkinCard": bool(body_bool(payload, "isPushkinCard")),
        "isOnline": bool(body_bool(payload, "isOnline")),
        "rejectionReason": None,
        "reviewedAt": None,
        "createdAt": datetime.now(timezone.utc).isoformat(),
    }
    MASTER_EVENTS.append(event)
    return {"event": _master_event_payload(event)}
