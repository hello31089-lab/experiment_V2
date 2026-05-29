import decimal
import uuid
from datetime import datetime
from typing import Optional

from sqlalchemy import JSON, Numeric, Text
from sqlmodel import Column, Field, SQLModel


# ── Reference tables ──────────────────────────────────────────────────────────

class City(SQLModel, table=True):
    __tablename__ = "cities"

    id: Optional[int] = Field(default=None, primary_key=True)
    name: str = Field(max_length=255)


class Interest(SQLModel, table=True):
    __tablename__ = "interests"

    id: Optional[int] = Field(default=None, primary_key=True)
    name: str = Field(max_length=255)


# ── Users ─────────────────────────────────────────────────────────────────────

class User(SQLModel, table=True):
    __tablename__ = "users"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    email: str = Field(max_length=255, unique=True, index=True)
    password_hash: str = Field(max_length=255)
    nickname: str = Field(max_length=255)
    photo_url: Optional[str] = Field(default=None, max_length=500)
    age: Optional[int] = Field(default=None)
    city_id: Optional[int] = Field(default=None, foreign_key="cities.id")
    about_me: Optional[str] = Field(default=None, sa_column=Column(Text, nullable=True))
    contacts: Optional[dict] = Field(default=None, sa_column=Column(JSON, nullable=True))
    # role values: USER | MASTER | ADMIN
    role: str = Field(default="USER", max_length=20)
    is_blocked: bool = Field(default=False)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class UserInterest(SQLModel, table=True):
    __tablename__ = "user_interests"

    user_id: uuid.UUID = Field(foreign_key="users.id", primary_key=True)
    interest_id: int = Field(foreign_key="interests.id", primary_key=True)


class UserBlock(SQLModel, table=True):
    __tablename__ = "user_blocks"

    blocker_id: uuid.UUID = Field(foreign_key="users.id", primary_key=True)
    blocked_id: uuid.UUID = Field(foreign_key="users.id", primary_key=True)
    created_at: datetime = Field(default_factory=datetime.utcnow)


# ── Master applications ───────────────────────────────────────────────────────

class MasterApplication(SQLModel, table=True):
    __tablename__ = "master_applications"

    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="users.id")
    description: Optional[str] = Field(default=None, sa_column=Column(Text, nullable=True))
    portfolio_url: Optional[str] = Field(default=None, max_length=500)
    photos_urls: Optional[dict] = Field(default=None, sa_column=Column(JSON, nullable=True))
    # status values: PENDING | APPROVED | REJECTED
    status: str = Field(default="PENDING", max_length=20)
    admin_comment: Optional[str] = Field(default=None, sa_column=Column(Text, nullable=True))
    created_at: datetime = Field(default_factory=datetime.utcnow)


# ── Events ────────────────────────────────────────────────────────────────────

class Event(SQLModel, table=True):
    __tablename__ = "events"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    master_id: uuid.UUID = Field(foreign_key="users.id")
    city_id: Optional[int] = Field(default=None, foreign_key="cities.id")
    title: str = Field(max_length=500)
    description: Optional[str] = Field(default=None, sa_column=Column(Text, nullable=True))
    event_date: Optional[datetime] = Field(default=None)
    location: Optional[str] = Field(default=None, max_length=500)
    price: Optional[decimal.Decimal] = Field(
        default=None, sa_column=Column(Numeric(10, 2), nullable=True)
    )
    is_free: bool = Field(default=False)
    category: Optional[str] = Field(default=None, max_length=100)
    tags: Optional[dict] = Field(default=None, sa_column=Column(JSON, nullable=True))
    is_pushkin_card: bool = Field(default=False)
    image_url: Optional[str] = Field(default=None, max_length=500)
    ticket_url: Optional[str] = Field(default=None, max_length=500)
    # status values: PENDING | PUBLISHED | HIDDEN | REJECTED
    status: str = Field(default="PENDING", max_length=20)
    rejection_reason: Optional[str] = Field(default=None, sa_column=Column(Text, nullable=True))
    created_at: datetime = Field(default_factory=datetime.utcnow)


class UserEvent(SQLModel, table=True):
    __tablename__ = "user_events"

    user_id: uuid.UUID = Field(foreign_key="users.id", primary_key=True)
    event_id: uuid.UUID = Field(foreign_key="events.id", primary_key=True)
    is_favorite: bool = Field(default=False)
    is_going: bool = Field(default=False)
    is_looking_company: bool = Field(default=False)
    has_ticket: bool = Field(default=False)
    updated_at: datetime = Field(default_factory=datetime.utcnow)


# ── Social ────────────────────────────────────────────────────────────────────

class Swipe(SQLModel, table=True):
    __tablename__ = "swipes"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    event_id: uuid.UUID = Field(foreign_key="events.id")
    from_user_id: uuid.UUID = Field(sa_column=Column("from_user_id", nullable=False))
    to_user_id: uuid.UUID = Field(sa_column=Column("to_user_id", nullable=False))
    # action values: LIKED | PASSED
    action: str = Field(max_length=20)
    is_mutual: bool = Field(default=False)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Notification(SQLModel, table=True):
    __tablename__ = "notifications"

    id: uuid.UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="users.id")
    # type values: MUTUAL_LIKE | NEW_LIKE | EVENT_CANCELED | MASTER_APPROVED | ...
    type: str = Field(max_length=50)
    message: str = Field(sa_column=Column(Text, nullable=False))
    is_read: bool = Field(default=False)
    related_event_id: Optional[uuid.UUID] = Field(default=None, foreign_key="events.id")
    related_user_id: Optional[uuid.UUID] = Field(default=None)
    created_at: datetime = Field(default_factory=datetime.utcnow)


# ── Moderation ────────────────────────────────────────────────────────────────

class Complaint(SQLModel, table=True):
    __tablename__ = "complaints"

    id: Optional[int] = Field(default=None, primary_key=True)
    reporter_id: uuid.UUID = Field(foreign_key="users.id")
    # target_type values: USER | EVENT | MASTER
    target_type: str = Field(max_length=20)
    target_id: uuid.UUID = Field(sa_column=Column("target_id", nullable=False))
    reason: str = Field(max_length=500)
    comment: Optional[str] = Field(default=None, sa_column=Column(Text, nullable=True))
    # status values: NEW | REVIEWED | RESOLVED
    status: str = Field(default="NEW", max_length=20)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class AdminLog(SQLModel, table=True):
    __tablename__ = "admin_logs"

    id: Optional[int] = Field(default=None, primary_key=True)
    admin_id: uuid.UUID = Field(foreign_key="users.id")
    action_type: str = Field(max_length=100)
    target_type: str = Field(max_length=100)
    target_id: uuid.UUID = Field(sa_column=Column("target_id", nullable=False))
    created_at: datetime = Field(default_factory=datetime.utcnow)
