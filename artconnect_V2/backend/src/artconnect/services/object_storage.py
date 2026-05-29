from __future__ import annotations

import os
from dataclasses import dataclass
from typing import Protocol

import boto3
from botocore.client import Config
from botocore.exceptions import BotoCoreError, ClientError


class ObjectStorageError(RuntimeError):
    """Raised when an object storage operation fails."""


@dataclass(frozen=True)
class StoredObject:
    key: str
    content: bytes
    content_type: str
    size: int


class ObjectStorage(Protocol):
    def put_bytes(self, key: str, content: bytes, content_type: str) -> None:
        """Store bytes by key."""

    def get_bytes(self, key: str) -> StoredObject:
        """Read object bytes by key."""

    def delete_object(self, key: str) -> None:
        """Delete object by key."""


class InMemoryObjectStorage:
    def __init__(self) -> None:
        self._objects: dict[str, StoredObject] = {}

    def put_bytes(self, key: str, content: bytes, content_type: str) -> None:
        self._objects[key] = StoredObject(
            key=key,
            content=content,
            content_type=content_type,
            size=len(content),
        )

    def get_bytes(self, key: str) -> StoredObject:
        stored = self._objects.get(key)
        if stored is None:
            raise ObjectStorageError("Object not found.")
        return stored

    def delete_object(self, key: str) -> None:
        self._objects.pop(key, None)


@dataclass(frozen=True)
class S3StorageSettings:
    endpoint_url: str
    bucket_name: str
    access_key_id: str
    secret_access_key: str
    region_name: str
    addressing_style: str

    @classmethod
    def from_env(cls) -> S3StorageSettings:
        return cls(
            endpoint_url=os.getenv("ARTCONNECT_S3_ENDPOINT_URL", "http://127.0.0.1:9000"),
            bucket_name=os.getenv("ARTCONNECT_S3_BUCKET", "artconnect-media"),
            access_key_id=os.getenv("ARTCONNECT_S3_ACCESS_KEY_ID", "artconnect"),
            secret_access_key=os.getenv("ARTCONNECT_S3_SECRET_ACCESS_KEY", "artconnect-secret"),
            region_name=os.getenv("ARTCONNECT_S3_REGION", "us-east-1"),
            addressing_style=os.getenv("ARTCONNECT_S3_ADDRESSING_STYLE", "path"),
        )


class S3ObjectStorage:
    def __init__(self, settings: S3StorageSettings) -> None:
        self._settings = settings
        self._bucket_ready = False
        self._client = boto3.client(
            "s3",
            endpoint_url=settings.endpoint_url,
            aws_access_key_id=settings.access_key_id,
            aws_secret_access_key=settings.secret_access_key,
            region_name=settings.region_name,
            config=Config(
                signature_version="s3v4",
                s3={"addressing_style": settings.addressing_style},
            ),
        )

    def put_bytes(self, key: str, content: bytes, content_type: str) -> None:
        self._ensure_bucket()
        try:
            self._client.put_object(
                Bucket=self._settings.bucket_name,
                Key=key,
                Body=content,
                ContentType=content_type,
            )
        except (BotoCoreError, ClientError) as exc:
            raise ObjectStorageError("Failed to upload object.") from exc

    def get_bytes(self, key: str) -> StoredObject:
        self._ensure_bucket()
        try:
            response = self._client.get_object(Bucket=self._settings.bucket_name, Key=key)
            content = response["Body"].read()
        except (BotoCoreError, ClientError) as exc:
            raise ObjectStorageError("Failed to read object.") from exc

        return StoredObject(
            key=key,
            content=content,
            content_type=response.get("ContentType") or "application/octet-stream",
            size=int(response.get("ContentLength") or len(content)),
        )

    def delete_object(self, key: str) -> None:
        self._ensure_bucket()
        try:
            self._client.delete_object(Bucket=self._settings.bucket_name, Key=key)
        except (BotoCoreError, ClientError) as exc:
            raise ObjectStorageError("Failed to delete object.") from exc

    def _ensure_bucket(self) -> None:
        if self._bucket_ready:
            return

        try:
            self._client.head_bucket(Bucket=self._settings.bucket_name)
        except ClientError as exc:
            error_code = str(exc.response.get("Error", {}).get("Code", ""))
            if error_code not in {"404", "NoSuchBucket", "NotFound"}:
                raise ObjectStorageError("Failed to check object storage bucket.") from exc
            self._create_bucket()
        except BotoCoreError as exc:
            raise ObjectStorageError("Failed to check object storage bucket.") from exc

        self._bucket_ready = True

    def _create_bucket(self) -> None:
        params: dict[str, object] = {"Bucket": self._settings.bucket_name}
        if self._settings.region_name != "us-east-1":
            params["CreateBucketConfiguration"] = {
                "LocationConstraint": self._settings.region_name,
            }

        try:
            self._client.create_bucket(**params)
        except (BotoCoreError, ClientError) as exc:
            raise ObjectStorageError("Failed to create object storage bucket.") from exc


def create_object_storage_from_env() -> ObjectStorage:
    backend = os.getenv("ARTCONNECT_STORAGE_BACKEND", "s3").lower()
    if backend == "memory":
        return InMemoryObjectStorage()
    if backend != "s3":
        raise ObjectStorageError(f"Unsupported object storage backend: {backend}")
    return S3ObjectStorage(S3StorageSettings.from_env())
