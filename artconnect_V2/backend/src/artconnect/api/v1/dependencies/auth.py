from fastapi import Header

from artconnect.core.exceptions import raise_api_unauthorized
from artconnect.core.store import ACCESS_TOKENS, USERS


def require_user(authorization: str | None = Header(default=None)) -> dict[str, object]:
    if authorization is None or not authorization.startswith("Bearer "):
        raise_api_unauthorized()

    token = authorization.removeprefix("Bearer ").strip()
    email = ACCESS_TOKENS.get(token)
    user = USERS.get(email or "")
    if user is None or user.get("status") == "deleted":
        raise_api_unauthorized()
    return user  # type: ignore[return-value]
