import uuid
from datetime import date, datetime
from typing import Annotated, Self

from pydantic import Field, model_validator
from pydantic_core import PydanticCustomError

from app.common.schemas import ApiModel
from app.modules.catalog.data import Frequency
from app.modules.households.schemas import CatalogKey, UserReference
from app.modules.routines.models import AssignmentMode
from app.modules.tasks.models import Priority
from app.modules.tasks.schemas import (
    DurationMinutes,
    LocalTime,
    Scale1To5,
    TaskDescription,
    TaskTitle,
)

Weekday = Annotated[int, Field(ge=0, le=6)]
MAX_ROUTINE_MEMBERS = 20
MIN_ROTATION_MEMBERS = 2

REQUIRED_FIELD_BY_FREQUENCY = {
    Frequency.WEEKLY: "weekdays",
    Frequency.MONTHLY: "day_of_month",
    Frequency.INTERVAL: "interval_days",
}


class RecurrenceSchema(ApiModel):
    frequency: Frequency
    weekdays: list[Weekday] | None = Field(default=None, max_length=7)
    day_of_month: Annotated[int, Field(ge=1, le=31)] | None = None
    interval_days: Annotated[int, Field(ge=2, le=365)] | None = None

    @model_validator(mode="after")
    def validate_fields(self) -> Self:
        required = REQUIRED_FIELD_BY_FREQUENCY.get(self.frequency)
        for field in REQUIRED_FIELD_BY_FREQUENCY.values():
            value = getattr(self, field)
            if field == required and not value:
                raise PydanticCustomError("missing", f"{field} is required for this frequency.")
            if field != required and value is not None:
                raise PydanticCustomError(
                    "conflicting_values", f"{field} does not apply to this frequency."
                )
        if self.weekdays is not None:
            if len(set(self.weekdays)) != len(self.weekdays):
                raise PydanticCustomError("duplicated", "Weekdays must be unique.")
            self.weekdays = sorted(self.weekdays)
        return self


class AssignmentSchema(ApiModel):
    mode: AssignmentMode
    member_ids: list[uuid.UUID] = Field(default_factory=list, max_length=MAX_ROUTINE_MEMBERS)

    @model_validator(mode="after")
    def validate_members(self) -> Self:
        if len(set(self.member_ids)) != len(self.member_ids):
            raise PydanticCustomError("duplicated", "Members must be unique.")
        count = len(self.member_ids)
        if self.mode is AssignmentMode.FIXED and count != 1:
            raise PydanticCustomError("out_of_range", "A fixed routine has exactly one member.")
        if self.mode is AssignmentMode.ROTATING and count < MIN_ROTATION_MEMBERS:
            raise PydanticCustomError("out_of_range", "A rotation needs two or more members.")
        if self.mode is AssignmentMode.FREE and count:
            raise PydanticCustomError("conflicting_values", "A free routine has no members.")
        return self


class RoutineRequest(ApiModel):
    title: TaskTitle
    description: TaskDescription | None = None
    category_key: CatalogKey
    activity_key: CatalogKey | None = None
    due_time: LocalTime | None = None
    estimated_duration_minutes: DurationMinutes
    effort: Scale1To5
    mental_load: Scale1To5
    priority: Priority = Priority.MEDIUM
    recurrence: RecurrenceSchema
    starts_on: date | None = None
    ends_on: date | None = None
    assignment: AssignmentSchema

    @model_validator(mode="after")
    def validate_period(self) -> Self:
        if self.starts_on and self.ends_on and self.ends_on < self.starts_on:
            raise PydanticCustomError("out_of_range", "ends_on cannot be before starts_on.")
        return self


class CreateRoutineRequest(RoutineRequest):
    pass


class UpdateRoutineRequest(RoutineRequest):
    version: int


class RoutineResponse(ApiModel):
    id: uuid.UUID
    title: str
    description: str | None
    category_key: str
    activity_key: str | None
    due_time: LocalTime | None
    estimated_duration_minutes: int
    effort: int
    mental_load: int
    priority: Priority
    recurrence: RecurrenceSchema
    recurrence_label: str
    starts_on: date
    ends_on: date | None
    assignment: AssignmentSchema
    members: list[UserReference]
    next_occurrence_on: date | None
    created_by: UserReference
    created_at: datetime
    version: int
