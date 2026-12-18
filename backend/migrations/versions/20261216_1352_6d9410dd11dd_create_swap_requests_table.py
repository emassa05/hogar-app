"""create swap requests table

Revision ID: 6d9410dd11dd
Revises: 56a906b01095
Create Date: 2026-12-16 13:52:05.700356+00:00

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "6d9410dd11dd"
down_revision: str | None = "56a906b01095"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "swap_requests",
        sa.Column("household_id", sa.Uuid(), nullable=False),
        sa.Column("type", sa.Enum("swap", "handover", name="swap_type"), nullable=False),
        sa.Column(
            "status",
            sa.Enum("pending", "accepted", "declined", "cancelled", name="swap_status"),
            nullable=False,
        ),
        sa.Column("requester_id", sa.Uuid(), nullable=False),
        sa.Column("recipient_id", sa.Uuid(), nullable=True),
        sa.Column("offered_task_id", sa.Uuid(), nullable=False),
        sa.Column("offered_participation_id", sa.Uuid(), nullable=False),
        sa.Column("requested_task_id", sa.Uuid(), nullable=True),
        sa.Column("requested_participation_id", sa.Uuid(), nullable=True),
        sa.Column("message", sa.String(length=200), nullable=True),
        sa.Column(
            "cancellation_reason",
            sa.Enum(
                "requester",
                "task_completed",
                "task_deleted",
                "member_left",
                name="swap_cancellation_reason",
            ),
            nullable=True,
        ),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("resolved_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("resolved_by", sa.Uuid(), nullable=True),
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.ForeignKeyConstraint(
            ["household_id"],
            ["households.id"],
            name=op.f("fk_swap_requests_household_id_households"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["offered_participation_id"],
            ["task_participations.id"],
            name=op.f("fk_swap_requests_offered_participation_id_task_participations"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["offered_task_id"],
            ["tasks.id"],
            name=op.f("fk_swap_requests_offered_task_id_tasks"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["recipient_id"],
            ["users.id"],
            name=op.f("fk_swap_requests_recipient_id_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["requested_participation_id"],
            ["task_participations.id"],
            name=op.f("fk_swap_requests_requested_participation_id_task_participations"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["requested_task_id"],
            ["tasks.id"],
            name=op.f("fk_swap_requests_requested_task_id_tasks"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["requester_id"],
            ["users.id"],
            name=op.f("fk_swap_requests_requester_id_users"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["resolved_by"],
            ["users.id"],
            name=op.f("fk_swap_requests_resolved_by_users"),
            ondelete="SET NULL",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_swap_requests")),
    )
    op.create_index(
        "ix_swap_requests_household_created",
        "swap_requests",
        ["household_id", "created_at"],
        unique=False,
    )
    op.create_index(
        op.f("ix_swap_requests_offered_participation_id"),
        "swap_requests",
        ["offered_participation_id"],
        unique=False,
    )
    op.create_index(
        op.f("ix_swap_requests_requested_participation_id"),
        "swap_requests",
        ["requested_participation_id"],
        unique=False,
    )


def downgrade() -> None:
    op.drop_index(op.f("ix_swap_requests_requested_participation_id"), table_name="swap_requests")
    op.drop_index(op.f("ix_swap_requests_offered_participation_id"), table_name="swap_requests")
    op.drop_index("ix_swap_requests_household_created", table_name="swap_requests")
    op.drop_table("swap_requests")
    for enum_name in ("swap_type", "swap_status", "swap_cancellation_reason"):
        op.execute(f"DROP TYPE IF EXISTS {enum_name}")
