import uuid
from datetime import datetime
from enum import StrEnum
from typing import Any

from sqlalchemy import JSON, Enum, ForeignKey, Index, String, text
from sqlalchemy.orm import Mapped, mapped_column

from app.common.database import Base, UuidPrimaryKeyMixin


def _enum[EnumT: StrEnum](enum_type: type[EnumT], name: str) -> Enum:
    return Enum(enum_type, name=name, values_callable=lambda members: [m.value for m in members])


class SuggestionStatus(StrEnum):
    PENDING_AGREEMENT = "pending_agreement"
    PENDING_APPROVAL = "pending_approval"
    APPROVED = "approved"
    REJECTED = "rejected"
    DISMISSED = "dismissed"
    OBSOLETE = "obsolete"


class AgreementDecision(StrEnum):
    PENDING = "pending"
    ACCEPTED = "accepted"
    DECLINED = "declined"


PENDING_STATUSES = (SuggestionStatus.PENDING_AGREEMENT, SuggestionStatus.PENDING_APPROVAL)


class Suggestion(UuidPrimaryKeyMixin, Base):
    __tablename__ = "suggestions"
    __table_args__ = (
        Index("ix_suggestions_household_created", "household_id", "created_at", "id"),
        Index(
            "uq_suggestions_pending_participation",
            "participation_id",
            unique=True,
            postgresql_where=text("status IN ('pending_agreement', 'pending_approval')"),
        ),
    )

    household_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("households.id", ondelete="CASCADE"))
    status: Mapped[SuggestionStatus] = mapped_column(_enum(SuggestionStatus, "suggestion_status"))
    summary: Mapped[str] = mapped_column(String(200))
    factors: Mapped[list[dict[str, Any]]] = mapped_column(JSON)
    task_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("tasks.id", ondelete="CASCADE"))
    participation_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("task_participations.id", ondelete="CASCADE")
    )
    from_user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    to_user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    from_decision: Mapped[AgreementDecision] = mapped_column(
        _enum(AgreementDecision, "agreement_decision"), default=AgreementDecision.PENDING
    )
    from_decided_at: Mapped[datetime | None]
    to_decision: Mapped[AgreementDecision] = mapped_column(
        _enum(AgreementDecision, "agreement_decision"), default=AgreementDecision.PENDING
    )
    to_decided_at: Mapped[datetime | None]
    created_at: Mapped[datetime]
    resolved_at: Mapped[datetime | None]
    resolved_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )

    @property
    def involved_ids(self) -> tuple[uuid.UUID, uuid.UUID]:
        return self.from_user_id, self.to_user_id

    @property
    def is_pending(self) -> bool:
        return self.status in PENDING_STATUSES

    @property
    def is_agreed(self) -> bool:
        return self.from_decision is self.to_decision is AgreementDecision.ACCEPTED

    def decide(self, user_id: uuid.UUID, decision: AgreementDecision, now: datetime) -> None:
        if user_id == self.from_user_id:
            self.from_decision, self.from_decided_at = decision, now
        else:
            self.to_decision, self.to_decided_at = decision, now
