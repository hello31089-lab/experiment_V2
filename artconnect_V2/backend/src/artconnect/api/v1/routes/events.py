from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import event_for_user, find_event, is_past_event
from artconnect.core.exceptions import api_error
from artconnect.core.store import USER_COMPANY_SEARCHES, USER_FAVORITES

router = APIRouter(prefix="/api/v1/events", tags=["events"])


@router.get("/{event_id}", response_model=None)
async def get_event_detail(
    event_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    event = find_event(event_id)
    if event is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Событие не найдено.")
    return {"event": event_for_user(event, user)}


@router.post("/{event_id}/favorite", response_model=None)
async def add_favorite(
    event_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if find_event(event_id) is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Событие не найдено.")
    USER_FAVORITES.setdefault(str(user["email"]), set()).add(event_id)
    return {"eventId": event_id, "isFavorite": True}


@router.delete("/{event_id}/favorite", response_model=None)
async def remove_favorite(
    event_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if find_event(event_id) is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Событие не найдено.")
    USER_FAVORITES.setdefault(str(user["email"]), set()).discard(event_id)
    return {"eventId": event_id, "isFavorite": False}


@router.post("/{event_id}/company-search", response_model=None)
async def enable_company_search(
    event_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    event = find_event(event_id)
    if event is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Событие не найдено.")
    if is_past_event(event):
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "event_already_passed",
            "Мероприятие уже прошло — искать компанию нельзя.",
        )
    if user.get("is_blocked"):
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "user_blocked",
            "Заблокированные пользователи не могут искать компанию.",
        )
    USER_COMPANY_SEARCHES.setdefault(str(user["email"]), set()).add(event_id)
    return {"eventId": event_id, "isLookingForCompany": True}


@router.delete("/{event_id}/company-search", response_model=None)
async def disable_company_search(
    event_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if find_event(event_id) is None:
        return api_error(status.HTTP_404_NOT_FOUND, "event_not_found", "Событие не найдено.")
    USER_COMPANY_SEARCHES.setdefault(str(user["email"]), set()).discard(event_id)
    return {"eventId": event_id, "isLookingForCompany": False}
