import uuid
from datetime import datetime

from sqlalchemy import func, literal, select, tuple_
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.suggestions.models import PENDING_STATUSES, Suggestion, SuggestionStatus
from app.modules.swaps.models import SwapRequest, SwapStatus

SuggestionCursor = tuple[datetime, uuid.UUID]


class SuggestionRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    def add(self, suggestion: Suggestion) -> None:
        self.session.add(suggestion)

    async def lock(self, household_id: uuid.UUID) -> None:
        lock_key = func.hashtextextended(f"suggestions:{household_id}", 0)
        await self.session.execute(select(func.pg_advisory_xact_lock(lock_key)))

    async def get(self, household_id: uuid.UUID, suggestion_id: uuid.UUID) -> Suggestion | None:
        return await self.session.scalar(
            select(Suggestion)
            .where(Suggestion.id == suggestion_id, Suggestion.household_id == household_id)
            .execution_options(populate_existing=True)
        )

    async def page(
        self,
        household_id: uuid.UUID,
        statuses: frozenset[SuggestionStatus],
        cursor: SuggestionCursor | None,
        limit: int,
    ) -> list[Suggestion]:
        statement = (
            select(Suggestion)
            .where(Suggestion.household_id == household_id)
            .order_by(Suggestion.created_at.desc(), Suggestion.id.desc())
            .limit(limit)
        )
        if statuses:
            statement = statement.where(Suggestion.status.in_(statuses))
        if cursor is not None:
            created_at, suggestion_id = cursor
            statement = statement.where(
                tuple_(Suggestion.created_at, Suggestion.id)
                < tuple_(literal(created_at, Suggestion.created_at.type), literal(suggestion_id))
            )
        return list(await self.session.scalars(statement))

    async def pending(self, household_id: uuid.UUID) -> list[Suggestion]:
        return list(
            await self.session.scalars(
                select(Suggestion)
                .where(
                    Suggestion.household_id == household_id,
                    Suggestion.status.in_(PENDING_STATUSES),
                )
                .order_by(Suggestion.created_at, Suggestion.id)
                .execution_options(populate_existing=True)
            )
        )

    async def refused(self, household_id: uuid.UUID) -> set[tuple[uuid.UUID, uuid.UUID]]:
        rows = await self.session.execute(
            select(Suggestion.participation_id, Suggestion.from_user_id).where(
                Suggestion.household_id == household_id,
                Suggestion.status.in_((SuggestionStatus.REJECTED, SuggestionStatus.DISMISSED)),
            )
        )
        return {(row.participation_id, row.from_user_id) for row in rows}

    async def swapping_participations(self, household_id: uuid.UUID) -> set[uuid.UUID]:
        requests = await self.session.scalars(
            select(SwapRequest).where(
                SwapRequest.household_id == household_id,
                SwapRequest.status == SwapStatus.PENDING,
            )
        )
        return {
            participation_id
            for request in requests
            for participation_id in (
                request.offered_participation_id,
                request.requested_participation_id,
            )
            if participation_id is not None
        }
