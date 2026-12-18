import uuid
from datetime import date, datetime, time
from enum import StrEnum
from typing import Any

from sqlalchemy import (
    JSON,
    CheckConstraint,
    Enum,
    ForeignKey,
    Index,
    SmallInteger,
    String,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.common.database import Base, TimestampMixin, UuidPrimaryKeyMixin


def _enum[EnumT: StrEnum](enum_type: type[EnumT], name: str) -> Enum:
    return Enum(enum_type, name=name, values_callable=lambda members: [m.value for m in members])


class Priority(StrEnum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"


class TaskKind(StrEnum):
    INDIVIDUAL = "individual"
    SHARED = "shared"


class TaskOrigin(StrEnum):
    MANUAL = "manual"
    ROUTINE = "routine"
    TEMPLATE = "template"
    UNPLANNED = "unplanned"


class TaskStatus(StrEnum):
    PENDING = "pending"
    OVERDUE = "overdue"
    COMPLETED = "completed"


class TaskEventType(StrEnum):
    CREATED = "created"
    UPDATED = "updated"
    ASSIGNED = "assigned"
    TAKEN = "taken"
    RELEASED = "released"
    COMPLETED = "completed"
    SWAPPED = "swapped"
    HANDED_OVER = "handed_over"
    DELETED = "deleted"
    COMMENT_MODERATED = "comment_moderated"


class Task(UuidPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "tasks"
    __table_args__ = (
        CheckConstraint(
            "estimated_duration_minutes BETWEEN 1 AND 1440", name="estimated_duration_range"
        ),
        CheckConstraint("effort BETWEEN 1 AND 5", name="effort_range"),
        CheckConstraint("mental_load BETWEEN 1 AND 5", name="mental_load_range"),
        Index("ix_tasks_household_due", "household_id", "due_date", "due_time"),
    )

    household_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("households.id", ondelete="CASCADE"))
    title: Mapped[str] = mapped_column(String(80))
    description: Mapped[str | None] = mapped_column(String(500))
    category_key: Mapped[str] = mapped_column(String(40))
    activity_key: Mapped[str | None] = mapped_column(String(40))
    due_date: Mapped[date]
    due_time: Mapped[time | None]
    estimated_duration_minutes: Mapped[int] = mapped_column(SmallInteger)
    effort: Mapped[int] = mapped_column(SmallInteger)
    mental_load: Mapped[int] = mapped_column(SmallInteger)
    priority: Mapped[Priority] = mapped_column(_enum(Priority, "task_priority"))
    kind: Mapped[TaskKind] = mapped_column(_enum(TaskKind, "task_kind"))
    origin: Mapped[TaskOrigin] = mapped_column(_enum(TaskOrigin, "task_origin"))
    routine_id: Mapped[uuid.UUID | None] = mapped_column(index=True)
    performed_on: Mapped[date | None]
    created_by: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    completed_at: Mapped[datetime | None]
    deleted_at: Mapped[datetime | None]
    version: Mapped[int] = mapped_column(default=1)

    participations: Mapped[list["Participation"]] = relationship(
        cascade="all, delete-orphan", lazy="raise", order_by="Participation.position"
    )

    __mapper_args__ = {"version_id_col": version}  # noqa: RUF012


class Participation(UuidPrimaryKeyMixin, Base):
    __tablename__ = "task_participations"
    __table_args__ = (
        Index(
            "uq_task_participations_assignee",
            "task_id",
            "assignee_id",
            unique=True,
            postgresql_where=text("assignee_id IS NOT NULL"),
        ),
        CheckConstraint("actual_duration_minutes BETWEEN 1 AND 1440", name="actual_duration_range"),
    )

    task_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("tasks.id", ondelete="CASCADE"), index=True
    )
    position: Mapped[int] = mapped_column(SmallInteger)
    assignee_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"), index=True
    )
    completed_at: Mapped[datetime | None]
    actual_duration_minutes: Mapped[int | None] = mapped_column(SmallInteger)


class TaskEvent(UuidPrimaryKeyMixin, Base):
    __tablename__ = "task_events"
    __table_args__ = (Index("ix_task_events_task_occurred", "task_id", "occurred_at", "id"),)

    task_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("tasks.id", ondelete="CASCADE"))
    household_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("households.id", ondelete="CASCADE"), index=True
    )
    type: Mapped[TaskEventType] = mapped_column(_enum(TaskEventType, "task_event_type"))
    actor_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id", ondelete="SET NULL"))
    occurred_at: Mapped[datetime]
    data: Mapped[dict[str, Any]] = mapped_column(JSON)
