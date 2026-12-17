import uuid
from datetime import date, datetime, time
from enum import StrEnum

from sqlalchemy import CheckConstraint, Enum, ForeignKey, SmallInteger, String, Uuid
from sqlalchemy.dialects.postgresql import ARRAY
from sqlalchemy.orm import Mapped, mapped_column

from app.common.database import Base, TimestampMixin, UuidPrimaryKeyMixin
from app.modules.catalog.data import Frequency
from app.modules.tasks.models import Priority


def _enum[EnumT: StrEnum](enum_type: type[EnumT], name: str) -> Enum:
    return Enum(enum_type, name=name, values_callable=lambda members: [m.value for m in members])


class AssignmentMode(StrEnum):
    FIXED = "fixed"
    ROTATING = "rotating"
    FREE = "free"


class Routine(UuidPrimaryKeyMixin, TimestampMixin, Base):
    __tablename__ = "routines"
    __table_args__ = (
        CheckConstraint(
            "estimated_duration_minutes BETWEEN 1 AND 1440", name="estimated_duration_range"
        ),
        CheckConstraint("effort BETWEEN 1 AND 5", name="effort_range"),
        CheckConstraint("mental_load BETWEEN 1 AND 5", name="mental_load_range"),
        CheckConstraint("ends_on IS NULL OR ends_on >= starts_on", name="period_order"),
    )

    household_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("households.id", ondelete="CASCADE"), index=True
    )
    title: Mapped[str] = mapped_column(String(80))
    description: Mapped[str | None] = mapped_column(String(500))
    category_key: Mapped[str] = mapped_column(String(40))
    activity_key: Mapped[str | None] = mapped_column(String(40))
    due_time: Mapped[time | None]
    estimated_duration_minutes: Mapped[int] = mapped_column(SmallInteger)
    effort: Mapped[int] = mapped_column(SmallInteger)
    mental_load: Mapped[int] = mapped_column(SmallInteger)
    priority: Mapped[Priority] = mapped_column(_enum(Priority, "task_priority"))
    frequency: Mapped[Frequency] = mapped_column(_enum(Frequency, "routine_frequency"))
    weekdays: Mapped[list[int] | None] = mapped_column(ARRAY(SmallInteger))
    day_of_month: Mapped[int | None] = mapped_column(SmallInteger)
    interval_days: Mapped[int | None] = mapped_column(SmallInteger)
    starts_on: Mapped[date]
    ends_on: Mapped[date | None]
    assignment_mode: Mapped[AssignmentMode] = mapped_column(
        _enum(AssignmentMode, "routine_assignment_mode")
    )
    member_ids: Mapped[list[uuid.UUID]] = mapped_column(ARRAY(Uuid))
    next_turn: Mapped[int] = mapped_column(SmallInteger, default=0)
    generated_until: Mapped[date | None]
    created_by: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    ended_at: Mapped[datetime | None]
    version: Mapped[int] = mapped_column(default=1)
