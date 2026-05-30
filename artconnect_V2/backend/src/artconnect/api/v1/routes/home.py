from fastapi import APIRouter, Depends, Query

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import events_for_user
from artconnect.core.store import HOME_BANNERS

router = APIRouter(prefix="/api/v1/home", tags=["home"])


@router.get("/banners")
async def get_home_banners(
    _user: dict[str, object] = Depends(require_user),
    city_id: str | None = Query(default=None, alias="cityId"),
) -> dict[str, object]:
    return {"items": HOME_BANNERS, "cityId": city_id}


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
