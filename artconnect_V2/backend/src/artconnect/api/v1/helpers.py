from datetime import datetime, timezone

from artconnect.core.store import (
    BANNER_EVENT_IDS,
    EVENTS,
    USER_COMPANY_SEARCHES,
    USER_FAVORITES,
    USERS,
)


def media_asset_url(asset_id: str) -> str:
    return f"/api/v1/media/assets/{asset_id}/content"


def find_city(city_id: str, cities: list[dict[str, object]]) -> dict[str, object] | None:
    return next((city for city in cities if city["id"] == city_id), None)


def find_event(event_id: str) -> dict[str, object] | None:
    resolved_id = BANNER_EVENT_IDS.get(event_id, event_id)
    return next((event for event in EVENTS if event["id"] == resolved_id), None)


def is_past_event(event: dict[str, object]) -> bool:
    start_at = datetime.fromisoformat(str(event["startAt"]))
    return start_at <= datetime.now(timezone.utc)


def companions_count(event_id: str) -> int:
    count = 0
    for email, event_ids in USER_COMPANY_SEARCHES.items():
        if event_id not in event_ids:
            continue
        user = USERS.get(email)
        if user and user.get("is_blocked"):
            continue
        count += 1
    return count


def event_for_user(event: dict[str, object], user: dict[str, object]) -> dict[str, object]:
    email = str(user["email"])
    event_id = str(event["id"])
    return {
        **event,
        "companionsCount": companions_count(event_id),
        "isFavorite": event_id in USER_FAVORITES.setdefault(email, set()),
        "isLookingForCompany": event_id in USER_COMPANY_SEARCHES.setdefault(email, set()),
    }


def events_for_user(
    user: dict[str, object],
    city_id: str | None = None,
) -> list[dict[str, object]]:
    user_interest_ids = {
        str(interest["id"])
        for interest in (user.get("interests") or [])
        if isinstance(interest, dict)
    }

    upcoming = [
        event for event in EVENTS
        if not is_past_event(event)
        and (
            city_id is None
            or event.get("isOnline")
            or event["city"]["id"] == city_id
        )
    ]

    def _sort_key(event: dict[str, object]) -> tuple[int, datetime]:
        tag_ids = {str(tag["id"]) for tag in event.get("tags", []) if isinstance(tag, dict)}
        is_relevant = bool(tag_ids & user_interest_ids)
        return (0 if is_relevant else 1, datetime.fromisoformat(str(event["startAt"])))

    upcoming.sort(key=_sort_key)

    email = str(user["email"])
    favorites = USER_FAVORITES.setdefault(email, set())
    company_searches = USER_COMPANY_SEARCHES.setdefault(email, set())

    return [
        {
            **event,
            "companionsCount": companions_count(str(event["id"])),
            "isFavorite": str(event["id"]) in favorites,
            "isLookingForCompany": str(event["id"]) in company_searches,
        }
        for event in upcoming
    ]
