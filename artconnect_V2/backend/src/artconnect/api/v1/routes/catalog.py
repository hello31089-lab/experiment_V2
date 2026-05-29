from fastapi import APIRouter, Depends

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.core.store import CITIES, INTERESTS

router = APIRouter(tags=["catalog"])


@router.get("/api/v1/interests")
async def get_interests(
    _user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    return {"items": INTERESTS}


@router.get("/api/v1/cities")
async def get_cities(
    _user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    return {"items": CITIES}
