from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from starlette.middleware.sessions import SessionMiddleware

from artconnect.core.env import load_local_env_file

load_local_env_file()

from artconnect.admin import create_admin
from artconnect.api.v1.router import router as api_router
from artconnect.core.exceptions import JsonApiException
from artconnect.services.object_storage import ObjectStorage, create_object_storage_from_env


def create_app(storage: ObjectStorage | None = None) -> FastAPI:
    app = FastAPI(title="ArtConnect Backend")
    app.state.object_storage = storage or create_object_storage_from_env()

    # SessionMiddleware must be added before Admin (admin uses cookie sessions)
    import os
    app.add_middleware(
        SessionMiddleware,
        secret_key=os.environ.get("ADMIN_SESSION_SECRET", "change-me-in-production-please"),
    )
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_credentials=False,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.exception_handler(JsonApiException)
    async def json_api_exception_handler(
        _request: Request,
        exc: JsonApiException,
    ) -> JSONResponse:
        from artconnect.core.exceptions import api_error
        return api_error(exc.status_code, exc.code, exc.message)

    @app.get("/health", tags=["system"])
    async def healthcheck() -> dict[str, str]:
        return {"status": "ok"}

    app.include_router(api_router)
    create_admin(app)

    return app


app = create_app()
