import uuid
from datetime import date, datetime
from enum import StrEnum
from typing import Literal

from pydantic import Field

from app.common.schemas import ApiModel, CursorPage
from app.modules.households.schemas import UserReference
from app.modules.suggestions.models import AgreementDecision, SuggestionStatus


class GenerationStatus(StrEnum):
    ACTIVE = "active"
    CAPACITY_NOT_CONFIGURED = "capacity_not_configured"
    THRESHOLD_NOT_CONFIGURED = "threshold_not_configured"


class AgreementRequest(ApiModel):
    decision: Literal["accept", "decline"]


class SuggestionFactor(ApiModel):
    code: str
    description: str
    member: UserReference | None
    value: float | None


class SuggestionJustification(ApiModel):
    summary: str
    factors: list[SuggestionFactor]


class SuggestionChange(ApiModel):
    task_id: uuid.UUID
    participation_id: uuid.UUID
    title: str
    due_date: date
    giver: UserReference = Field(alias="from")
    receiver: UserReference = Field(alias="to")


class SuggestionAgreement(ApiModel):
    member: UserReference
    decision: AgreementDecision
    decided_at: datetime | None


class SuggestionResponse(ApiModel):
    id: uuid.UUID
    status: SuggestionStatus
    justification: SuggestionJustification
    changes: list[SuggestionChange]
    agreements: list[SuggestionAgreement]
    created_at: datetime
    resolved_at: datetime | None
    resolved_by: UserReference | None


class SuggestionPageResponse(CursorPage[SuggestionResponse]):
    generation_status: GenerationStatus
