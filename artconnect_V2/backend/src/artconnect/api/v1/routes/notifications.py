from fastapi import APIRouter, Depends

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.core.store import USER_NOTIFICATIONS

router = APIRouter(prefix="/api/v1/notifications", tags=["notifications"])


@router.get("/summary")
async def get_notifications_summary(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    items = USER_NOTIFICATIONS.get(str(user["email"]), [])
    unread_count = sum(1 for item in items if item["status"] == "unread")
    return {"hasUnread": unread_count > 0, "unreadCount": unread_count}


@router.get("")
async def get_notifications(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    items = USER_NOTIFICATIONS.get(str(user["email"]), [])
    sorted_items = sorted(items, key=lambda n: str(n.get("createdAt", "")), reverse=True)
    public_items = [
        {
            "id": item["id"],
            "title": item["title"],
            "text": item["text"],
            "status": item["status"],
            "createdAt": item["createdAt"],
        }
        for item in sorted_items
    ]
    return {"items": public_items}


@router.post("/read")
async def mark_all_notifications_read(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    for item in USER_NOTIFICATIONS.get(str(user["email"]), []):
        item["status"] = "read"
    return {"hasUnread": False, "unreadCount": 0}
