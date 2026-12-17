import uuid
from datetime import date, datetime
from typing import Annotated, Self

from pydantic import StringConstraints, model_validator
from pydantic_core import PydanticCustomError

from app.common.schemas import ApiModel
from app.modules.households.schemas import UserReference
from app.modules.swaps.models import CancellationReason, SwapStatus, SwapType

SwapMessage = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)]


class CreateSwapRequest(ApiModel):
    type: SwapType
    offered_participation_id: uuid.UUID
    requested_participation_id: uuid.UUID | None = None
    recipient_user_id: uuid.UUID | None = None
    message: SwapMessage | None = None

    @model_validator(mode="after")
    def check_type_fields(self) -> Self:
        if self.type is SwapType.SWAP:
            if self.requested_participation_id is None:
                raise PydanticCustomError(
                    "required", "A swap needs the participation you want in exchange."
                )
            if self.recipient_user_id is not None:
                raise PydanticCustomError(
                    "not_allowed", "A swap goes to the person responsible for it."
                )
        elif self.requested_participation_id is not None:
            raise PydanticCustomError(
                "not_allowed", "A handover does not ask for anything in exchange."
            )
        return self


class ParticipationReference(ApiModel):
    task_id: uuid.UUID
    participation_id: uuid.UUID
    title: str
    due_date: date
    assignee: UserReference | None


class SwapRequestResponse(ApiModel):
    id: uuid.UUID
    type: SwapType
    status: SwapStatus
    requester: UserReference
    recipient: UserReference | None
    offered: ParticipationReference
    requested: ParticipationReference | None
    message: str | None
    cancellation_reason: CancellationReason | None
    created_at: datetime
    resolved_at: datetime | None
    resolved_by: UserReference | None
