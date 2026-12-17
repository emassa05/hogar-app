import uuid
from http import HTTPStatus

from fastapi import APIRouter

from app.common.database import SessionDependency
from app.common.pagination import CursorQuery, LimitQuery
from app.modules.auth.dependencies import CurrentUser
from app.modules.notifications.schemas import NotificationPageResponse, NotificationSettingsPayload
from app.modules.notifications.service import NotificationService
from app.modules.notifications.settings_service import NotificationSettingsService

router = APIRouter(prefix="/notifications", tags=["Notificaciones"])
settings_router = APIRouter(prefix="/users/me/notification-settings", tags=["Notificaciones"])


@router.get("")
async def list_notifications(
    current_user: CurrentUser,
    session: SessionDependency,
    household_id: uuid.UUID | None = None,
    unread_only: bool = False,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> NotificationPageResponse:
    return await NotificationService(session).list(
        current_user.id, household_id, unread_only, cursor, limit
    )


@router.post("/read-all", status_code=HTTPStatus.NO_CONTENT)
async def mark_all_notifications_read(
    current_user: CurrentUser, session: SessionDependency, household_id: uuid.UUID | None = None
) -> None:
    await NotificationService(session).mark_all_read(current_user.id, household_id)


@router.post("/{notification_id}/read", status_code=HTTPStatus.NO_CONTENT)
async def mark_notification_read(
    notification_id: uuid.UUID, current_user: CurrentUser, session: SessionDependency
) -> None:
    await NotificationService(session).mark_read(current_user.id, notification_id)


@settings_router.get("")
async def get_notification_settings(
    current_user: CurrentUser, session: SessionDependency
) -> NotificationSettingsPayload:
    return await NotificationSettingsService(session).get(current_user.id)


@settings_router.put("")
async def replace_notification_settings(
    payload: NotificationSettingsPayload, current_user: CurrentUser, session: SessionDependency
) -> NotificationSettingsPayload:
    return await NotificationSettingsService(session).replace(current_user.id, payload)
