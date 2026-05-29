from fastapi import APIRouter, Depends, Query

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import events_for_user, find_event, is_past_event
from artconnect.core.store import HOME_BANNERS

router = APIRouter(prefix="/api/v1/home", tags=["home"])


@router.get("/banners")
async def get_home_banners(
    _user: dict[str, object] = Depends(require_user),
    city_id: str | None = Query(default=None, alias="cityId"),
) -> dict[str, object]:
    valid = [
        banner for banner in HOME_BANNERS
        if (linked := find_event(str(banner["id"]))) is not None
        and not is_past_event(linked)
    ]
    return {"items": valid, "cityId": city_id}


@router.get("/events")
async def get_home_events(
    user: dict[str, object] = Depends(require_user),
    city_id: str | None = Query(default=None, alias="cityId"),
) -> dict[str, object]:
    items = events_for_user(user, city_id)
    return {
        "items": items,
        "pagination": {"limit": len(items), "offset": 0, "total": len(items)},
    }
