from secrets import token_urlsafe

from fastapi import APIRouter, Depends, Header, status
from fastapi.responses import JSONResponse, Response

from artconnect.api.v1.dependencies.auth import require_user
from artconnect.core.exceptions import api_error
from artconnect.core.parsing import body_str
from artconnect.core.store import (
    ACCESS_TOKENS,
    CITIES,
    REFRESH_TOKENS,
    USERS,
    USER_BLOCKS,
    USER_COMPANY_SEARCHES,
    USER_FAVORITES,
    USER_LIKES,
    USER_MUTUAL_INTERESTS,
    USER_NOTIFICATIONS,
    USER_SKIPS,
)

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


def public_user(user: dict[str, object]) -> dict[str, object]:
    return {
        "id": user["id"],
        "email": user["email"],
        "name": user["name"],
        "age": user.get("age"),
        "role": user["role"],
        "status": user["status"],
        "onboardingCompleted": user["onboardingCompleted"],
        "interests": user["interests"],
        "city": user["city"],
        "about": user.get("about"),
        "photoUrl": user.get("avatarUrl"),
    }


def next_step(user: dict[str, object]) -> str:
    return "main" if user["onboardingCompleted"] is True else "onboarding_interests"


def issue_session(user: dict[str, object]) -> dict[str, object]:
    access_token = token_urlsafe(32)
    refresh_token = token_urlsafe(32)
    email = str(user["email"])
    ACCESS_TOKENS[access_token] = email
    REFRESH_TOKENS[refresh_token] = email
    return {
        "accessToken": access_token,
        "refreshToken": refresh_token,
        "nextStep": next_step(user),
        "user": public_user(user),
    }


@router.post("/login", response_model=None)
async def login(payload: dict[str, object]) -> dict[str, object] | JSONResponse:
    email = body_str(payload, "email").lower()
    password = body_str(payload, "password")
    user = USERS.get(email)
    if user is None or user["password"] != password:
        return api_error(
            status.HTTP_401_UNAUTHORIZED,
            "invalid_credentials",
            "Неверный email или пароль.",
        )
    return issue_session(user)


@router.post("/register", response_model=None, status_code=status.HTTP_201_CREATED)
async def register(payload: dict[str, object]) -> dict[str, object] | JSONResponse:
    email = body_str(payload, "email").lower()
    password = body_str(payload, "password")
    name = body_str(payload, "name")
    if not email or not password or not name:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "validation_error",
            "Заполните email, пароль и имя.",
        )
    if email in USERS:
        return api_error(
            status.HTTP_409_CONFLICT,
            "email_exists",
            "Пользователь с таким email уже зарегистрирован.",
        )

    user: dict[str, object] = {
        "id": f"usr_{len(USERS) + 1}",
        "email": email,
        "password": password,
        "name": name,
        "age": None,
        "role": "user",
        "status": "active",
        "onboardingCompleted": False,
        "interests": [],
        "city": CITIES[0],
        "tagline": "",
        "about": "",
        "avatarUrl": "",
        "contacts": [],
    }
    USERS[email] = user
    USER_FAVORITES[email] = set()
    USER_COMPANY_SEARCHES[email] = set()
    USER_LIKES[email] = set()
    USER_SKIPS[email] = set()
    USER_BLOCKS[email] = set()
    USER_MUTUAL_INTERESTS[email] = set()
    USER_NOTIFICATIONS[email] = []
    return issue_session(user)


@router.get("/me")
async def get_current_user(
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object]:
    return {"nextStep": next_step(user), "user": public_user(user)}


@router.post("/refresh", response_model=None)
async def refresh_session(payload: dict[str, object]) -> dict[str, object] | JSONResponse:
    refresh_token = body_str(payload, "refreshToken")
    email = REFRESH_TOKENS.pop(refresh_token, None)
    user = USERS.get(email or "")
    if user is None:
        return api_error(
            status.HTTP_401_UNAUTHORIZED,
            "invalid_refresh_token",
            "Сессия истекла. Войдите заново.",
        )
    return issue_session(user)


@router.post("/logout", response_model=None, status_code=status.HTTP_204_NO_CONTENT)
async def logout(
    payload: dict[str, object],
    authorization: str | None = Header(default=None),
) -> Response:
    refresh_token = body_str(payload, "refreshToken")
    REFRESH_TOKENS.pop(refresh_token, None)
    if authorization is not None and authorization.startswith("Bearer "):
        ACCESS_TOKENS.pop(authorization.removeprefix("Bearer ").strip(), None)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.patch("/me/email", response_model=None)
async def change_email(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    current_password = body_str(payload, "currentPassword")
    new_email = body_str(payload, "newEmail").lower()
    if not current_password or not new_email:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "validation_error",
            "Заполните текущий пароль и новый email.",
        )
    if user["password"] != current_password:
        return api_error(
            status.HTTP_401_UNAUTHORIZED,
            "invalid_password",
            "Неверный пароль.",
        )
    if new_email in USERS:
        return api_error(
            status.HTTP_409_CONFLICT,
            "email_exists",
            "Пользователь с таким email уже зарегистрирован.",
        )
    old_email = str(user["email"])
    USERS.pop(old_email)
    user["email"] = new_email
    USERS[new_email] = user
    for store in (USER_FAVORITES, USER_COMPANY_SEARCHES, USER_LIKES, USER_SKIPS,
                  USER_BLOCKS, USER_MUTUAL_INTERESTS, USER_NOTIFICATIONS):
        if old_email in store:  # type: ignore[operator]
            store[new_email] = store.pop(old_email)  # type: ignore[literal-required]
    return issue_session(user)


@router.patch("/me/password", response_model=None)
async def change_password(
    payload: dict[str, object],
    user: dict[str, object] = Depends(require_user),
) -> dict[str, object] | JSONResponse:
    current_password = body_str(payload, "currentPassword")
    new_password = body_str(payload, "newPassword")
    if not current_password or not new_password:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "validation_error",
            "Заполните текущий и новый пароль.",
        )
    if user["password"] != current_password:
        return api_error(
            status.HTTP_401_UNAUTHORIZED,
            "invalid_password",
            "Неверный текущий пароль.",
        )
    if len(new_password) < 8:
        return api_error(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "password_too_short",
            "Новый пароль должен содержать не менее 8 символов.",
        )
    user["password"] = new_password
    return {"success": True}


@router.delete("/me", response_model=None, status_code=status.HTTP_204_NO_CONTENT)
async def delete_account(
    authorization: str | None = Header(default=None),
    user: dict[str, object] = Depends(require_user),
) -> Response:
    user["status"] = "deleted"
    if authorization is not None and authorization.startswith("Bearer "):
        token = authorization.removeprefix("Bearer ").strip()
        ACCESS_TOKENS.pop(token, None)
    email = str(user["email"])
    for token, tok_email in list(REFRESH_TOKENS.items()):
        if tok_email == email:
            REFRESH_TOKENS.pop(token, None)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
