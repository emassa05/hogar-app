import uuid
from datetime import date, datetime, time
from typing import Annotated, Any, Self

from pydantic import AfterValidator, Field, PlainSerializer, StringConstraints, model_validator
from pydantic_core import PydanticCustomError

from app.common.schemas import ApiModel
from app.modules.households.schemas import CatalogKey, UserReference
from app.modules.tasks.models import (
    Priority,
    TaskEventType,
    TaskKind,
    TaskOrigin,
    TaskStatus,
)

MIN_SHARED_PARTICIPANTS = 2
MAX_SHARED_PARTICIPANTS = 10

TaskTitle = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=80)]
TaskDescription = Annotated[str, StringConstraints(strip_whitespace=True, max_length=500)]
DurationMinutes = Annotated[int, Field(ge=1, le=1440)]
Scale1To5 = Annotated[int, Field(ge=1, le=5)]
ParticipantCount = Annotated[int, Field(ge=1, le=MAX_SHARED_PARTICIPANTS)]


def _truncate_to_minutes(value: time) -> time:
    return value.replace(second=0, microsecond=0, tzinfo=None)


LocalTime = Annotated[
    time,
    AfterValidator(_truncate_to_minutes),
    PlainSerializer(lambda value: value.strftime("%H:%M"), return_type=str),
]

NON_NULLABLE_TASK_FIELDS = (
    "title",
    "category_key",
    "due_date",
    "estimated_duration_minutes",
    "effort",
    "mental_load",
    "priority",
)


class CreateTaskRequest(ApiModel):
    title: TaskTitle
    description: TaskDescription | None = None
    category_key: CatalogKey
    activity_key: CatalogKey | None = None
    due_date: date
    due_time: LocalTime | None = None
    estimated_duration_minutes: DurationMinutes
    effort: Scale1To5
    mental_load: Scale1To5
    priority: Priority = Priority.MEDIUM
    kind: TaskKind
    participant_count: ParticipantCount | None = None
    assignee_user_ids: list[uuid.UUID] = Field(default_factory=list)

    @model_validator(mode="after")
    def validate_participants(self) -> Self:
        if self.kind is TaskKind.INDIVIDUAL and self.participant_count not in (None, 1):
            raise PydanticCustomError(
                "conflicting_values", "Individual tasks have exactly one participation."
            )
        if self.kind is TaskKind.SHARED and (
            self.participant_count is not None and self.participant_count < MIN_SHARED_PARTICIPANTS
        ):
            raise PydanticCustomError(
                "out_of_range", "Shared tasks need between 2 and 10 participations."
            )
        if len(set(self.assignee_user_ids)) != len(self.assignee_user_ids):
            raise PydanticCustomError("duplicated", "Assignees must be unique.")
        if len(self.assignee_user_ids) > self.resolved_participant_count:
            raise PydanticCustomError(
                "out_of_range", "There are more assignees than participations."
            )
        return self

    @property
    def resolved_participant_count(self) -> int:
        if self.kind is TaskKind.INDIVIDUAL:
            return 1
        return self.participant_count or max(MIN_SHARED_PARTICIPANTS, len(self.assignee_user_ids))


class UpdateTaskRequest(ApiModel):
    version: int
    title: TaskTitle | None = None
    description: TaskDescription | None = None
    category_key: CatalogKey | None = None
    activity_key: CatalogKey | None = None
    due_date: date | None = None
    due_time: LocalTime | None = None
    estimated_duration_minutes: DurationMinutes | None = None
    effort: Scale1To5 | None = None
    mental_load: Scale1To5 | None = None
    priority: Priority | None = None

    @model_validator(mode="after")
    def require_changes(self) -> Self:
        changes = self.model_fields_set - {"version"}
        if not changes:
            raise ValueError("At least one field besides version must be provided.")
        for required in NON_NULLABLE_TASK_FIELDS:
            if required in changes and getattr(self, required) is None:
                raise ValueError(f"{required} cannot be null.")
        return self

    def changes(self) -> dict[str, Any]:
        return self.model_dump(exclude_unset=True, exclude={"version"})


class CreateUnplannedTaskRequest(ApiModel):
    title: TaskTitle
    category_key: CatalogKey
    activity_key: CatalogKey | None = None
    performed_on: date
    actual_duration_minutes: DurationMinutes
    effort: Scale1To5
    mental_load: Scale1To5
    priority: Priority = Priority.MEDIUM
    confirm_despite_similar: bool = False


class SimilarTaskResponse(ApiModel):
    task_id: uuid.UUID
    title: str
    date: date
    assignees: list[UserReference]


class AssignParticipationRequest(ApiModel):
    user_id: uuid.UUID | None


class CompleteParticipationRequest(ApiModel):
    actual_duration_minutes: DurationMinutes | None = None


class ParticipationResponse(ApiModel):
    id: uuid.UUID
    assignee: UserReference | None
    status: TaskStatus
    completed_at: datetime | None
    actual_duration_minutes: int | None


class TaskResponse(ApiModel):
    id: uuid.UUID
    household_id: uuid.UUID
    title: str
    description: str | None
    category_key: str
    category_name: str
    activity_key: str | None
    activity_name: str | None
    due_date: date
    due_time: LocalTime | None
    estimated_duration_minutes: int
    effort: int
    mental_load: int
    priority: Priority
    kind: TaskKind
    status: TaskStatus
    origin: TaskOrigin
    participations: list[ParticipationResponse]
    reference_duration_minutes: float | None
    load_share: float
    routine_id: uuid.UUID | None
    performed_on: date | None
    created_by: UserReference
    created_at: datetime
    updated_at: datetime
    completed_at: datetime | None
    version: int


class TaskEventResponse(ApiModel):
    id: uuid.UUID
    type: TaskEventType
    actor: UserReference | None
    occurred_at: datetime
    data: dict[str, Any]
