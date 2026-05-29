import os

from sqladmin.authentication import AuthenticationBackend
from sqlmodel import Session, select
from starlette.requests import Request
from starlette.responses import RedirectResponse

from artconnect.db import engine
from artconnect.models import User

ADMIN_ROLES = {"ADMIN"}
# Fallback secret for local dev when no real admin user exists in DB yet
_FALLBACK_EMAIL = os.environ.get("ADMIN_FALLBACK_EMAIL", "")
_FALLBACK_PASSWORD = os.environ.get("ADMIN_FALLBACK_PASSWORD", "")


class AdminAuth(AuthenticationBackend):
    async def login(self, request: Request) -> bool:
        form = await request.form()
        email = str(form.get("username", "")).lower().strip()
        password = str(form.get("password", ""))

        # Fallback credentials from env (useful before DB users are seeded)
        if _FALLBACK_EMAIL and email == _FALLBACK_EMAIL and password == _FALLBACK_PASSWORD:
            request.session.update({"admin_email": email, "admin_id": "fallback"})
            return True

        with Session(engine) as session:
            user = session.exec(select(User).where(User.email == email)).first()

        if user is None or user.role not in ADMIN_ROLES:
            return False

        # MVP: plain-text comparison; replace with bcrypt when auth is hardened
        if user.password_hash != password:
            return False

        request.session.update({"admin_email": user.email, "admin_id": str(user.id)})
        return True

    async def logout(self, request: Request) -> bool:
        request.session.clear()
        return True

    async def authenticate(self, request: Request) -> bool | RedirectResponse:
        if "admin_id" not in request.session:
            return RedirectResponse(request.url_for("admin:login"), status_code=302)
        return True
