from app.common.database import Base
from app.common.idempotency import IdempotencyRecord
from app.modules.auth.models import (
    AuthSession,
    LoginThrottle,
    PhoneVerification,
    RefreshToken,
    SmsDispatch,
)
from app.modules.households.models import (
    AvailabilityException,
    AvailabilitySlot,
    Household,
    Invitation,
    Membership,
    PreferredActivity,
    Restriction,
    TemplateApplication,
)
from app.modules.swaps.models import SwapRequest
from app.modules.tasks.models import Participation, Task, TaskEvent
from app.modules.users.models import User

metadata = Base.metadata

__all__ = [
    "AuthSession",
    "AvailabilityException",
    "AvailabilitySlot",
    "Household",
    "IdempotencyRecord",
    "Invitation",
    "LoginThrottle",
    "Membership",
    "Participation",
    "PhoneVerification",
    "PreferredActivity",
    "RefreshToken",
    "Restriction",
    "SmsDispatch",
    "SwapRequest",
    "Task",
    "TaskEvent",
    "TemplateApplication",
    "User",
    "metadata",
]
