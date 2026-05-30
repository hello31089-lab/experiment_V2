from fastapi import APIRouter

from artconnect.api.v1.routes import (
    admin,
    articles,
    auth,
    catalog,
    events,
    home,
    legacy,
    master,
    media,
    notifications,
    together,
    users,
)

router = APIRouter()

router.include_router(auth.router)
router.include_router(users.router)
router.include_router(users.public_router)
router.include_router(catalog.router)
router.include_router(home.router)
router.include_router(articles.router)
router.include_router(events.router)
router.include_router(together.router)
router.include_router(notifications.router)
router.include_router(media.router)
router.include_router(master.router)
router.include_router(admin.router)
router.include_router(legacy.router)
