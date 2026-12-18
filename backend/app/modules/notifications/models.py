import uuid
from datetime import datetime, time
from enum import StrEnum
from typing import Any

from sqlalchemy import JSON, Enum, ForeignKey, Index, String, UniqueConstraint, func
from sqlalchemy.orm import Mapped, mapped_column

from app.common.database import Base, UuidPrimaryKeyMixin


class NotificationType(StrEnum):
    TASK_REMINDER = "task_reminder"
    TASK_DUE = "task_due"
    ROUTINE_WITHOUT_CANDIDATE = "routine_without_candidate"
    SWAP_REQUEST = "swap_request"
    SWAP_RESOLVED = "swap_resolved"
    SUGGESTION_PENDING = "suggestion_pending"
    SUGGESTION_RESOLVED = "suggestion_resolved"
    MEMBER_JOINED = "member_joined"


class Notification(UuidPrimaryKeyMixin, Base):
    __tablename__ = "notifications"
    __table_args__ = (
        Index("ix_notifications_inbox", "user_id", "created_at", "id"),
        UniqueConstraint("user_id", "dedup_key"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    household_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("households.id", ondelete="CASCADE"), index=True
    )
    type: Mapped[NotificationType] = mapped_column(
        Enum(
            NotificationType,
            name="notification_type",
            values_callable=lambda members: [m.value for m in members],
        )
    )
    title: Mapped[str] = mapped_column(String(120))
    body: Mapped[str] = mapped_column(String(500))
    data: Mapped[dict[str, Any]] = mapped_column(JSON)
    dedup_key: Mapped[str | None] = mapped_column(String(120))
    read_at: Mapped[datetime | None]
    created_at: Mapped[datetime] = mapped_column(server_default=func.now())


class NotificationSettings(Base):
    __tablename__ = "notification_settings"

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    muted: Mapped[bool]
    muted_types: Mapped[list[str]] = mapped_column(JSON)
    quiet_start: Mapped[time | None]
    quiet_end: Mapped[time | None]
    reminder_lead_minutes: Mapped[int | None]


class NotificationScan(Base):
    __tablename__ = "notification_scans"

    name: Mapped[str] = mapped_column(String(40), primary_key=True)
    scanned_until: Mapped[datetime]
