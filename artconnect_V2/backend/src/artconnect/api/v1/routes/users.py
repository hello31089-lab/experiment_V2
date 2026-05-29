from datetime import datetime, timezone
from secrets import token_urlsafe

from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.api.v1.helpers import find_city, media_asset_url
from artconnect.api.v1.routes.auth import issue_session
from artconnect.core.exceptions import api_error
from artconnect.core.parsing import body_dict_list, body_int, body_str, body_str_list
from artconnect.core.store import (
    CITIES,
    CONTACT_TYPES,
    INTERESTS,
    MASTER_APPLICATIONS,
    MEDIA_ASSETS,
    USER_BLOCKS,
    USER_MUTUAL_INTERESTS,
    USER_REPORTS,
    USERS,
)

router = APIRouter(prefix="/api/v1/users/me", tags=["users"])
public_router = APIRouter(prefix="/api/v1/users", tags=["users"])


def _contact_label(contact_type: str) -> str:
    return {
        "telegram": "Telegram",
        "vk": "VK",
        "whatsapp": "WhatsApp",
        "phone": "Телефон",
        "website": "Сайт",
    }.get(contact_type, "Ссылка")


def _contact_icon(contact_type: str) -> str:
    return {
        "telegram": "telegram",
        "vk": "vk",
        "whatsapp": "whatsapp",
        "phone": "phone",
        "website": "link",
    }.get(contact_type, "link")


def _contact_url(contact_type: str, value: str) -> str:
    if value.startswith(("http://", "https://", "tel:")):
        return value
    if contact_type == "telegram":
        return f"https://t.me/{value.lstrip('@')}"
    if contact_type == "vk":
        return f"https://vk.com/{value.removeprefix('vk.com/').removeprefix('@')}"
    if contact_type == "whatsapp":
        digits = "".join(ch for ch in value if ch.isdigit())
        return f"https://wa.me/{digits}"
    if contact_type == "phone":
        return f"tel:{value}"
    return f"https://{value}"


def _public_contacts(user: dict[str, object]) -> list[dict[str, object]]:
    contacts = user.get("contacts")
    if not isinstance(contacts, list):
        return []

    result = []
    for index, contact in enumerate(contacts):
        if not isinstance(contact, dict):
            continue
        contact_type = str(contact.get("type", "")).strip()
        value = str(contact.get("value", "")).strip()
        if contact_type not in CONTACT_TYPES or not value:
            continue
        result.append(
            {
                "id": f"contact_{index + 1}",
                "type": contact_type,
                "label": _contact_label(contact_type),
                "value": value,
                "url": _contact_url(contact_type, value),
                "icon": _contact_icon(contact_type),
            }
        )
    return result


def _profile_settings(user: dict[str, object]) -> list[dict[str, str]]:
    settings = [
        {
            "id": "edit_profile",
            "title": "Настройки аккаунта",
            "subtitle": "Имя, описание и короткий статус",
        },
        {
            "id": "avatar",
            "title": "Фото профиля",
            "subtitle": "Загрузить свою фотографию",
        },
        {
            "id": "contacts",
            "title": "Контакты для связи",
            "subtitle": "Telegram, VK, WhatsApp, телефон или сайт",
        },
        {
            "id": "interests",
            "title": "Интересы",
            "subtitle": "Подборки, ремесла и форматы встреч",
        },
        {
            "id": "change_email",
            "title": "Сменить email",
            "subtitle": "Изменить адрес электронной почты",
        },
        {
            "id": "change_password",
            "title": "Сменить пароль",
            "subtitle": "Обновить пароль для входа",
        },
        {
            "id": "delete_account",
            "title": "Удалить аккаунт",
            "subtitle": "Удалить профиль и все данные",
        },
    ]

    role = str(user.get("role", "user"))
    email = str(user.get("email", ""))
    application = MASTER_APPLICATIONS.get(email)

    if role == "master":
        settings.append(
            {
                "id": "master_studio",
                "title": "Вы мастер",
                "subtitle": "Управление мастерской и мероприятиями",
            }
        )
    elif application and application["status"] == "pending":
        settings.append(
            {
                "id": "master_application",
                "title": "Заявка мастера",
                "subtitle": "На рассмотрении",
            }
        )
    elif application and application["status"] == "rejected":
        settings.append(
            {
                "id": "master_application",
                "title": "Заявка мастера",
                "subtitle": "Отклонена — можно подать повторно",
            }
        )
    else:
        settings.append(
            {
                "id": "become_master",
                "title": "Стать мастером",
                "subtitle": "Подтвердить мастерскую и создавать мероприятия",
            }
        )

    return settings


def profile_payload(user: dict[str, object]) -> dict[str, object]:
    interests = user.get("interests")
    interest_values = interests if isinstance(interests, list) else []
    interest_names = [
        str(interest["name"])
        for interest in interest_values
        if isinstance(interest, dict)
    ]

    role = str(user.get("role", "user"))
    is_master = role == "master"
    email = str(user.get("email", ""))
    application = MASTER_APPLICATIONS.get(email)

    result: dict[str, object] = {
        "name": user.get("name", ""),
        "age": user.get("age"),
        "about": user.get("about", ""),
        "tagline": user.get("tagline", ""),
        "avatarUrl": user.get("avatarUrl") or "",
        "interests": interest_names,
        "contacts": _public_contacts(user),
        "settings": _profile_settings(user),
        "isMaster": is_master,
        "masterApplicationStatus": None,
    }

    if application:
        result["masterApplicationStatus"] = {
            "status": application["status"],
            "rejectionReason": application.get("rejectionReason"),
        }

    if is_master:
        result["masterProfile"] = {
            "studioTitle": user.get("studioTitle", ""),
            "portfolioUrl": user.get("portfolioUrl", ""),
            "portfolioAssetIds": user.get("portfolioAssetIds") or [],
        }
        result["studio"] = user.get("studio") or {}

    return result


def _save_contacts(
    user: dict[str, object],
    contacts_payload: list[dict[str, object]],
) -> JSONResponse | None:
    contacts: list[dict[str, str]] = []
    for item in contacts_payload:
        contact_type = str(item.get("type", "")).strip().lower()
        value = str(item.get("value", "")).strip()
        if not value:
            continue
        if contact_type not in CONTACT_TYPES:
            return api_error(
                status.HTTP_422_UNPROCESSABLE_ENTITY,
                "invalid_contact_type",
                "Передан неподдерживаемый тип контакта.",
            )
        contacts.append({"type": contact_type, "value": value})
    if not contacts:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "contacts_required",
            "Необходимо указать хотя бы один контакт.",
        )
    user["contacts"] = contacts
    return None


@router.get("/profile")
async def get_my_profile(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    return {"profile": profile_payload(user)}


@router.patch("/profile", response_model=None)
async def update_my_profile(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    name = body_str(payload, "name")
    if not name:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "name_required",
            "Имя профиля обязательно.",
        )
    age = body_int(payload, "age")
    if age is not None and (age < 14 or age > 120):
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_age",
            "Возраст должен быть от 14 до 120 лет.",
        )
    user["name"] = name
    user["tagline"] = body_str(payload, "tagline")
    user["about"] = body_str(payload, "about")
    if age is not None:
        user["age"] = age
    return {"profile": profile_payload(user)}


@router.put("/contacts", response_model=None)
async def update_my_contacts(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    error = _save_contacts(user, body_dict_list(payload, "contacts"))
    if error is not None:
        return error
    return {"profile": profile_payload(user)}


@router.put("/avatar", response_model=None)
async def update_my_avatar(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    asset_id = body_str(payload, "assetId")
    asset = MEDIA_ASSETS.get(asset_id)
    if asset is None:
        return api_error(status.HTTP_404_NOT_FOUND, "asset_not_found", "Файл не найден.")
    if asset["ownerUserId"] != user["id"]:
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "asset_forbidden",
            "Нет доступа к этому файлу.",
        )
    if asset["purpose"] != "avatar":
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_avatar_asset",
            "Для аватара нужен файл с purpose=avatar.",
        )

    user["avatarAssetId"] = asset_id
    user["avatarUrl"] = media_asset_url(asset_id)
    return {"profile": profile_payload(user)}


@router.get("/city")
async def get_user_city(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    return {"city": user.get("city")}


@router.put("/city", response_model=None)
async def save_user_city(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    city = find_city(body_str(payload, "cityId"), CITIES)
    if city is None:
        return api_error(status.HTTP_404_NOT_FOUND, "city_not_found", "Город не найден.")
    user["city"] = city
    return {"city": city}


@router.put("/interests", response_model=None)
async def save_user_interests(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    interest_ids = set(body_str_list(payload, "interestIds"))
    interests = [interest for interest in INTERESTS if str(interest["id"]) in interest_ids]
    if not interest_ids or len(interests) != len(interest_ids):
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "invalid_interests",
            "Передайте существующие интересы.",
        )
    user["interests"] = interests
    user["onboardingCompleted"] = True
    return issue_session(user)


@router.get("/master-application")
async def get_master_application(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    email = str(user["email"])
    application = MASTER_APPLICATIONS.get(email)
    return {"application": application}


@router.post("/master-application", response_model=None)
async def submit_master_application(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if str(user.get("role", "")) == "master":
        return api_error(
            status.HTTP_409_CONFLICT,
            "already_master",
            "Вы уже являетесь мастером.",
        )
    if str(user.get("status", "")) == "blocked":
        return api_error(
            status.HTTP_403_FORBIDDEN,
            "user_blocked",
            "Заблокированный пользователь не может подать заявку.",
        )

    email = str(user["email"])
    existing = MASTER_APPLICATIONS.get(email)
    if existing and existing["status"] == "pending":
        return api_error(
            status.HTTP_409_CONFLICT,
            "application_pending",
            "Заявка уже находится на рассмотрении.",
        )

    description = body_str(payload, "description")
    portfolio_url = body_str(payload, "portfolioUrl")
    portfolio_asset_ids = body_str_list(payload, "portfolioAssetIds")

    if not description:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "description_required",
            "Заполните описание себя как мастера.",
        )

    application: dict[str, object] = {
        "userId": user["id"],
        "userEmail": email,
        "userName": user.get("name", ""),
        "status": "pending",
        "description": description,
        "portfolioUrl": portfolio_url,
        "portfolioAssetIds": portfolio_asset_ids,
        "createdAt": datetime.now(timezone.utc).isoformat(),
        "reviewedAt": None,
        "rejectionReason": None,
    }
    MASTER_APPLICATIONS[email] = application
    return {"application": application}


# ── Public user profile ────────────────────────────────────────────────────────

def _find_user_by_id(user_id: str) -> dict[str, object] | None:
    return next((u for u in USERS.values() if u["id"] == user_id), None)


def _is_blocked(viewer: dict[str, object], target: dict[str, object]) -> bool:
    viewer_email = str(viewer["email"])
    target_id = str(target["id"])
    viewer_id = str(viewer["id"])
    target_email = str(target["email"])
    viewer_blocks = USER_BLOCKS.setdefault(viewer_email, set())
    target_blocks = USER_BLOCKS.setdefault(target_email, set())
    return target_id in viewer_blocks or viewer_id in target_blocks


def _has_mutual_interest(viewer: dict[str, object], target: dict[str, object]) -> bool:
    viewer_email = str(viewer["email"])
    target_id = str(target["id"])
    return target_id in USER_MUTUAL_INTERESTS.setdefault(viewer_email, set())


@public_router.get("/{user_id}/profile", response_model=None)
async def get_public_profile(
    user_id: str,
    viewer: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    target = _find_user_by_id(user_id)
    if target is None or target.get("status") in ("deleted", "blocked"):
        return api_error(status.HTTP_404_NOT_FOUND, "user_not_found", "Пользователь не найден.")

    if _is_blocked(viewer, target):
        return api_error(status.HTTP_403_FORBIDDEN, "access_denied", "Профиль недоступен.")

    interests = target.get("interests")
    interest_names = [
        str(i["name"]) for i in (interests if isinstance(interests, list) else [])
        if isinstance(i, dict)
    ]

    has_mutual = _has_mutual_interest(viewer, target)
    is_master = str(target.get("role", "")) == "master"

    profile: dict[str, object] = {
        "id": target["id"],
        "name": target.get("name", ""),
        "age": target.get("age"),
        "city": target.get("city"),
        "about": target.get("about", ""),
        "avatarUrl": target.get("avatarUrl") or "",
        "interests": interest_names,
        "isMaster": is_master,
        "contacts": _public_contacts(target) if has_mutual else [],
        "hasMutualInterest": has_mutual,
    }

    if is_master:
        profile["masterProfile"] = {
            "studioTitle": target.get("studioTitle", ""),
            "portfolioUrl": target.get("portfolioUrl", ""),
            "portfolioAssetIds": target.get("portfolioAssetIds") or [],
        }

    return {"profile": profile}


@public_router.post("/{user_id}/report", response_model=None)
async def report_user(
    user_id: str,
    payload: dict[str, object],
    viewer: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    target = _find_user_by_id(user_id)
    if target is None or target.get("status") == "deleted":
        return api_error(status.HTTP_404_NOT_FOUND, "user_not_found", "Пользователь не найден.")

    reason = body_str(payload, "reason")
    report: dict[str, object] = {
        "id": f"rpt_{token_urlsafe(8)}",
        "reporterUserId": viewer["id"],
        "targetUserId": user_id,
        "reason": reason,
        "createdAt": datetime.now(timezone.utc).isoformat(),
    }
    USER_REPORTS.append(report)
    return {"success": True}


@public_router.post("/{user_id}/block", response_model=None)
async def block_user(
    user_id: str,
    viewer: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    if viewer["id"] == user_id:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "cannot_block_self",
            "Нельзя заблокировать самого себя.",
        )
    target = _find_user_by_id(user_id)
    if target is None or target.get("status") == "deleted":
        return api_error(status.HTTP_404_NOT_FOUND, "user_not_found", "Пользователь не найден.")

    viewer_email = str(viewer["email"])
    target_email = str(target["email"])

    USER_BLOCKS.setdefault(viewer_email, set()).add(user_id)
    USER_BLOCKS.setdefault(target_email, set()).add(str(viewer["id"]))

    return {"success": True, "blocked": True}
