import uuid
from datetime import datetime

from sqlalchemy import literal, select, tuple_
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.comments.models import Comment

CommentCursor = tuple[datetime, uuid.UUID]


class CommentRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    def add(self, comment: Comment) -> None:
        self.session.add(comment)

    async def get(self, task_id: uuid.UUID, comment_id: uuid.UUID) -> Comment | None:
        return await self.session.scalar(
            select(Comment)
            .where(
                Comment.id == comment_id,
                Comment.task_id == task_id,
                Comment.deleted_at.is_(None),
            )
            .with_for_update()
        )

    async def page(
        self, task_id: uuid.UUID, cursor: CommentCursor | None, limit: int
    ) -> list[Comment]:
        statement = (
            select(Comment)
            .where(Comment.task_id == task_id, Comment.deleted_at.is_(None))
            .order_by(Comment.created_at, Comment.id)
            .limit(limit)
        )
        if cursor is not None:
            created_at, comment_id = cursor
            statement = statement.where(
                tuple_(Comment.created_at, Comment.id)
                > tuple_(literal(created_at, Comment.created_at.type), literal(comment_id))
            )
        return list(await self.session.scalars(statement))
