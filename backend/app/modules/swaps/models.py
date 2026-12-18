import uuid
from datetime import datetime
from enum import StrEnum

from sqlalchemy import Enum, ForeignKey, Index, String
from sqlalchemy.orm import Mapped, mapped_column

from app.common.database import Base, UuidPrimaryKeyMixin


def _enum[EnumT: StrEnum](enum_type: type[EnumT], name: str) -> Enum:
    return Enum(enum_type, name=name, values_callable=lambda members: [m.value for m in members])


class SwapType(StrEnum):
    SWAP = "swap"
    HANDOVER = "handover"


class SwapStatus(StrEnum):
    PENDING = "pending"
    ACCEPTED = "accepted"
    DECLINED = "declined"
    CANCELLED = "cancelled"


class CancellationReason(StrEnum):
    REQUESTER = "requester"
    TASK_COMPLETED = "task_completed"
    TASK_DELETED = "task_deleted"
    MEMBER_LEFT = "member_left"


class SwapRequest(UuidPrimaryKeyMixin, Base):
    __tablename__ = "swap_requests"
    __table_args__ = (Index("ix_swap_requests_household_created", "household_id", "created_at"),)

    household_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("households.id", ondelete="CASCADE"))
    type: Mapped[SwapType] = mapped_column(_enum(SwapType, "swap_type"))
    status: Mapped[SwapStatus] = mapped_column(_enum(SwapStatus, "swap_status"))
    requester_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    recipient_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    offered_task_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("tasks.id", ondelete="CASCADE"))
    offered_participation_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("task_participations.id", ondelete="CASCADE"), index=True
    )
    requested_task_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("tasks.id", ondelete="CASCADE")
    )
    requested_participation_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("task_participations.id", ondelete="CASCADE"), index=True
    )
    message: Mapped[str | None] = mapped_column(String(200))
    cancellation_reason: Mapped[CancellationReason | None] = mapped_column(
        _enum(CancellationReason, "swap_cancellation_reason")
    )
    created_at: Mapped[datetime]
    resolved_at: Mapped[datetime | None]
    resolved_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
