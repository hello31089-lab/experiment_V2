from datetime import datetime, timezone
from secrets import token_urlsafe

from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import event_for_user
from artconnect.core.exceptions import api_error
from artconnect.core.store import (
    EVENTS,
    TOGETHER_CARDS,
    TOGETHER_LIKES,
    USER_COMPANY_SEARCHES,
    USER_FAVORITES,
    USER_LIKES,
    USER_MUTUAL_INTERESTS,
    USER_NOTIFICATIONS,
    USER_SKIPS,
)

router = APIRouter(prefix="/api/v1/together", tags=["together"])


@router.get("/cards")
async def get_together_cards(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    email = str(user["email"])
    liked_cards = USER_LIKES.setdefault(email, set())
    skipped_cards = USER_SKIPS.setdefault(email, set())
    items = []
    for card in TOGETHER_CARDS:
        if str(card["cardId"]) in skipped_cards:
            continue
        viewer_state = {
            **card["viewerState"],  # type: ignore[dict-item]
            "hasLiked": str(card["cardId"]) in liked_cards,
        }
        items.append({**card, "viewerState": viewer_state})
    return {"items": items}


@router.get("/likes")
async def get_together_likes(
    _user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    return {"items": TOGETHER_LIKES}


@router.get("/going-events")
async def get_together_going_events(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    email = str(user["email"])
    event_ids = USER_COMPANY_SEARCHES.setdefault(email, set())
    items = [event_for_user(event, user) for event in EVENTS if str(event["id"]) in event_ids]
    return {"items": items}


@router.get("/favorites")
async def get_together_favorites(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    email = str(user["email"])
    event_ids = USER_FAVORITES.setdefault(email, set())
    items = [event_for_user(event, user) for event in EVENTS if str(event["id"]) in event_ids]
    return {"items": items}


@router.post("/cards/{card_id}/like", response_model=None)
async def like_together_card(
    card_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    card = next((c for c in TOGETHER_CARDS if c["cardId"] == card_id), None)
    if card is None:
        return api_error(status.HTTP_404_NOT_FOUND, "card_not_found", "Анкета не найдена.")

    email = str(user["email"])
    already_liked = card_id in USER_LIKES.setdefault(email, set())
    USER_LIKES[email].add(card_id)

    if not already_liked and card["viewerState"].get("hasMutualInterest"):  # type: ignore[union-attr]
        card_user = card.get("user") or {}
        card_event = card.get("event") or {}
        notification: dict[str, object] = {
            "id": f"ntf_{token_urlsafe(8)}",
            "title": "Взаимный интерес!",
            "text": (
                f"{card_user.get('name', 'Пользователь')} тоже хочет пойти"
                f" на «{card_event.get('title', 'мероприятие')}»."
                " Вы можете связаться и договориться о встрече."
            ),
            "status": "unread",
            "createdAt": datetime.now(timezone.utc).isoformat(),
            "relatedEventId": card_event.get("id"),
            "relatedUserId": card_user.get("id"),
        }
        USER_NOTIFICATIONS.setdefault(email, []).insert(0, notification)
        other_user_id = str(card_user.get("id", ""))
        if other_user_id:
            USER_MUTUAL_INTERESTS.setdefault(email, set()).add(other_user_id)

    return {"cardId": card_id, "status": "liked"}


@router.post("/cards/{card_id}/skip", response_model=None)
async def skip_together_card(
    card_id: str,
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if not any(card["cardId"] == card_id for card in TOGETHER_CARDS):
        return api_error(status.HTTP_404_NOT_FOUND, "card_not_found", "Анкета не найдена.")
    USER_SKIPS.setdefault(str(user["email"]), set()).add(card_id)
    return {"cardId": card_id, "status": "skipped"}
