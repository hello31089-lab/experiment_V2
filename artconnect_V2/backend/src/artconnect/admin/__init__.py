import os

from fastapi import FastAPI
from sqladmin import Admin

from artconnect.admin.auth import AdminAuth
from artconnect.admin.views import (
    AdminLogAdmin,
    CityAdmin,
    ComplaintAdmin,
    EventAdmin,
    InterestAdmin,
    MasterApplicationAdmin,
    NotificationAdmin,
    SwipeAdmin,
    UserAdmin,
    UserEventAdmin,
)
from artconnect.db import engine

_SECRET_KEY = os.environ.get("ADMIN_SESSION_SECRET", "change-me-in-production-please")


def create_admin(app: FastAPI) -> Admin:
    auth = AdminAuth(secret_key=_SECRET_KEY)
    admin = Admin(app, engine, authentication_backend=auth, title="ArtConnect Admin")

    # Core moderation views (A-2, A-3, A-4, A-5, A-6)
    admin.add_view(MasterApplicationAdmin)
    admin.add_view(EventAdmin)
    admin.add_view(ComplaintAdmin)
    admin.add_view(UserAdmin)

    # Audit log (A-8)
    admin.add_view(AdminLogAdmin)

    # Reference data
    admin.add_view(CityAdmin)
    admin.add_view(InterestAdmin)

    # Read-only analytics views
    admin.add_view(NotificationAdmin)
    admin.add_view(SwipeAdmin)
    admin.add_view(UserEventAdmin)

    return admin
