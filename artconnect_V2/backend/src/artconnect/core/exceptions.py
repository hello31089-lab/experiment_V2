from fastapi import status
from fastapi.responses import JSONResponse


class JsonApiException(Exception):
    def __init__(self, status_code: int, code: str, message: str) -> None:
        self.status_code = status_code
        self.code = code
        self.message = message


def api_error(status_code: int, code: str, message: str) -> JSONResponse:
    return JSONResponse(
        status_code=status_code,
        content={"error": {"code": code, "message": message}},
    )


def raise_api_unauthorized() -> None:
    raise JsonApiException(status.HTTP_401_UNAUTHORIZED, "auth_required", "Нужна авторизация.")
