import uuid
from collections.abc import Iterable
from datetime import datetime
from typing import Any

from sqlalchemy import ColumnElement, func, select, tuple_, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.notifications.models import Notification, NotificationSettings


class NotificationRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    def add_all(self, notifications: list[Notification]) -> None:
        self.session.add_all(notifications)

    async def page(
        self,
        user_id: uuid.UUID,
        household_id: uuid.UUID | None,
        unread_only: bool,
        after: tuple[datetime, uuid.UUID] | None,
        limit: int,
    ) -> list[Notification]:
        query = (
            select(Notification)
            .where(*self._filters(user_id, household_id, unread_only))
            .order_by(Notification.created_at.desc(), Notification.id.desc())
            .limit(limit)
        )
        if after is not None:
            query = query.where(tuple_(Notification.created_at, Notification.id) < after)
        return list(await self.session.scalars(query))

    async def count_unread(self, user_id: uuid.UUID, household_id: uuid.UUID | None) -> int:
        return (
            await self.session.scalar(
                select(func.count(Notification.id)).where(
                    *self._filters(user_id, household_id, unread_only=True)
                )
            )
            or 0
        )

    async def get_owned(
        self, notification_id: uuid.UUID, user_id: uuid.UUID
    ) -> Notification | None:
        return await self.session.scalar(
            select(Notification).where(
                Notification.id == notification_id, Notification.user_id == user_id
            )
        )

    async def mark_all_read(
        self, user_id: uuid.UUID, household_id: uuid.UUID | None, now: datetime
    ) -> None:
        await self.session.execute(
            update(Notification)
            .where(*self._filters(user_id, household_id, unread_only=True))
            .values(read_at=now)
        )

    async def settings_of(
        self, user_ids: Iterable[uuid.UUID]
    ) -> dict[uuid.UUID, NotificationSettings]:
        rows = await self.session.scalars(
            select(NotificationSettings).where(NotificationSettings.user_id.in_(user_ids)),
            execution_options={"autoflush": False, "populate_existing": True},
        )
        return {settings.user_id: settings for settings in rows}

    async def save_settings(self, user_id: uuid.UUID, values: dict[str, Any]) -> None:
        await self.session.execute(
            insert(NotificationSettings)
            .values(user_id=user_id, **values)
            .on_conflict_do_update(index_elements=[NotificationSettings.user_id], set_=values)
        )

    @staticmethod
    def _filters(
        user_id: uuid.UUID, household_id: uuid.UUID | None, unread_only: bool
    ) -> list[ColumnElement[bool]]:
        filters = [Notification.user_id == user_id]
        if household_id is not None:
            filters.append(Notification.household_id == household_id)
        if unread_only:
            filters.append(Notification.read_at.is_(None))
        return filters
