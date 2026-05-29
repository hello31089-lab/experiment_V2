from secrets import token_urlsafe

from fastapi import APIRouter, Depends, File, Form, Request, UploadFile, status
from fastapi.responses import JSONResponse, Response
from starlette.concurrency import run_in_threadpool

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import media_asset_url
from artconnect.core.exceptions import JsonApiException, api_error
from artconnect.core.store import IMAGE_CONTENT_TYPES, IMAGE_EXTENSIONS, MAX_MEDIA_BYTES, MEDIA_ASSETS, MEDIA_PURPOSES
from artconnect.services.object_storage import ObjectStorageError

router = APIRouter(prefix="/api/v1/media", tags=["media"])


def _media_key(purpose: str, user: dict[str, object], asset_id: str, content_type: str) -> str:
    extension = IMAGE_EXTENSIONS[content_type]
    return f"{purpose}/{user['id']}/{asset_id}{extension}"


def _media_asset_payload(asset: dict[str, object]) -> dict[str, object]:
    asset_id = str(asset["id"])
    return {
        "id": asset_id,
        "purpose": asset["purpose"],
        "objectKey": asset["objectKey"],
        "url": media_asset_url(asset_id),
        "contentType": asset["contentType"],
        "size": asset["size"],
        "ownerUserId": asset["ownerUserId"],
    }


async def _read_upload(file: UploadFile) -> bytes:  # noqa: F821
    content = await file.read(MAX_MEDIA_BYTES + 1)
    if len(content) > MAX_MEDIA_BYTES:
        raise JsonApiException(
            status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            "media_file_too_large",
            "Файл слишком большой. Максимальный размер — 10 МБ.",
        )
    if not content:
        raise JsonApiException(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "empty_media_file",
            "Файл пустой.",
        )
    return content


def _storage_error() -> JSONResponse:
    return api_error(
        status.HTTP_503_SERVICE_UNAVAILABLE,
        "object_storage_unavailable",
        "Файловое хранилище временно недоступно.",
    )


@router.post("/assets", response_model=None, status_code=status.HTTP_201_CREATED)
async def upload_media_asset(
    request: Request,
    purpose: str = Form(...),
    file: UploadFile = File(...),  # noqa: F821
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    normalized_purpose = purpose.strip().lower()
    if normalized_purpose not in MEDIA_PURPOSES:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_media_purpose",
            "Передан неподдерживаемый тип медиа.",
        )

    content_type = (file.content_type or "").lower()
    if content_type not in IMAGE_CONTENT_TYPES:
        return api_error(
            status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            "unsupported_media_type",
            "Можно загружать только JPEG, PNG или WebP.",
        )

    content = await _read_upload(file)
    asset_id = f"ast_{token_urlsafe(12)}"
    object_key = _media_key(normalized_purpose, user, asset_id, content_type)
    storage = request.app.state.object_storage
    try:
        await run_in_threadpool(storage.put_bytes, object_key, content, content_type)
    except ObjectStorageError:
        return _storage_error()

    asset: dict[str, object] = {
        "id": asset_id,
        "purpose": normalized_purpose,
        "objectKey": object_key,
        "contentType": content_type,
        "size": len(content),
        "ownerUserId": user["id"],
    }
    MEDIA_ASSETS[asset_id] = asset
    return {"asset": _media_asset_payload(asset)}


@router.get("/assets/{asset_id}/content", response_model=None)
async def get_media_asset_content(
    asset_id: str,
    request: Request,
) -> Response | JSONResponse:
    asset = MEDIA_ASSETS.get(asset_id)
    if asset is None:
        return api_error(status.HTTP_404_NOT_FOUND, "asset_not_found", "Файл не найден.")

    storage = request.app.state.object_storage
    try:
        stored = await run_in_threadpool(storage.get_bytes, str(asset["objectKey"]))
    except ObjectStorageError:
        return api_error(status.HTTP_404_NOT_FOUND, "asset_not_found", "Файл не найден.")

    return Response(
        content=stored.content,
        media_type=stored.content_type,
        headers={"Cache-Control": "public, max-age=86400"},
    )


@router.delete("/assets/{asset_id}", response_model=None, status_code=status.HTTP_204_NO_CONTENT)
async def delete_media_asset(
    asset_id: str,
    request: Request,
    user: dict[str, object] = Depends(require_user),
) -> Response | JSONResponse:
    asset = MEDIA_ASSETS.get(asset_id)
    if asset is None:
        return api_error(status.HTTP_404_NOT_FOUND, "asset_not_found", "Файл не найден.")
    if asset["ownerUserId"] != user["id"]:
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "asset_forbidden",
            "Нет доступа к этому файлу.",
        )

    storage = request.app.state.object_storage
    try:
        await run_in_threadpool(storage.delete_object, str(asset["objectKey"]))
    except ObjectStorageError:
        return _storage_error()

    MEDIA_ASSETS.pop(asset_id, None)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
