from app.common.database import Base
from app.common.idempotency import IdempotencyRecord
from app.modules.auth.models import (
    AuthSession,
    LoginThrottle,
    PhoneVerification,
    RefreshToken,
    SmsDispatch,
)
from app.modules.comments.models import Comment
from app.modules.households.capacity_models import CapacityDistribution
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
from app.modules.notifications.models import Notification, NotificationScan
from app.modules.routines.models import Routine
from app.modules.suggestions.models import Suggestion
from app.modules.swaps.models import SwapRequest
from app.modules.tasks.models import Participation, Task, TaskEvent
from app.modules.users.models import User

metadata = Base.metadata

__all__ = [
    "AuthSession",
    "AvailabilityException",
    "AvailabilitySlot",
    "CapacityDistribution",
    "Comment",
    "Household",
    "IdempotencyRecord",
    "Invitation",
    "LoginThrottle",
    "Membership",
    "Notification",
    "NotificationScan",
    "Participation",
    "PhoneVerification",
    "PreferredActivity",
    "RefreshToken",
    "Restriction",
    "Routine",
    "SmsDispatch",
    "Suggestion",
    "SwapRequest",
    "Task",
    "TaskEvent",
    "TemplateApplication",
    "User",
    "metadata",
]
