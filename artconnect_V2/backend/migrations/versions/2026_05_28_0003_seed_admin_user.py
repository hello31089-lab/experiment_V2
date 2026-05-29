"""seed admin user

Revision ID: 0003
Revises: 0002
Create Date: 2026-05-28 00:00:00.000000

Credentials are taken from env vars at migration time:
  ADMIN_EMAIL     — defaults to admin@artconnect.ru
  ADMIN_PASSWORD  — required, no default (migration fails if missing)
  ADMIN_NICKNAME  — defaults to Администратор
"""

import os
import uuid
from datetime import datetime, timezone

import sqlalchemy as sa
from alembic import op

revision = "0003"
down_revision = "0002"
branch_labels = None
depends_on = None

_TABLE = "users"


def _credentials() -> tuple[str, str, str]:
    email = os.environ.get("ADMIN_EMAIL", "admin@artconnect.ru")
    password = os.environ.get("ADMIN_PASSWORD", "")
    nickname = os.environ.get("ADMIN_NICKNAME", "Администратор")
    if not password:
        raise RuntimeError(
            "ADMIN_PASSWORD env var is required to run the seed_admin_user migration."
        )
    return email, password, nickname


def upgrade() -> None:
    email, password, nickname = _credentials()

    conn = op.get_bind()

    # Skip if an admin already exists (idempotent)
    existing = conn.execute(
        sa.text("SELECT id FROM users WHERE role = 'ADMIN' LIMIT 1")
    ).fetchone()
    if existing:
        return

    conn.execute(
        sa.text(
            """
            INSERT INTO users (id, email, password_hash, nickname, role, is_blocked, created_at)
            VALUES (:id, :email, :password_hash, :nickname, 'ADMIN', false, :created_at)
            ON CONFLICT (email) DO UPDATE SET role = 'ADMIN'
            """
        ),
        {
            "id": str(uuid.uuid4()),
            "email": email,
            "password_hash": password,
            "nickname": nickname,
            "created_at": datetime.now(timezone.utc),
        },
    )


def downgrade() -> None:
    email, _, _ = _credentials()
    op.get_bind().execute(
        sa.text("DELETE FROM users WHERE email = :email AND role = 'ADMIN'"),
        {"email": email},
    )
