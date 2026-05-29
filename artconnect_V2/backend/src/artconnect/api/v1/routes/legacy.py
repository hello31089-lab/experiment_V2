from fastapi import APIRouter

from artconnect.core.store import GALLERY_PAYLOAD, PROFILE_PAYLOAD, TOGETHER_PAYLOAD

router = APIRouter(tags=["api"])


@router.get("/api/together")
async def get_together_dashboard() -> dict[str, object]:
    return TOGETHER_PAYLOAD


@router.get("/api/profile")
async def get_profile() -> dict[str, object]:
    return PROFILE_PAYLOAD


@router.get("/api/gallery")
async def get_gallery() -> dict[str, object]:
    return GALLERY_PAYLOAD
