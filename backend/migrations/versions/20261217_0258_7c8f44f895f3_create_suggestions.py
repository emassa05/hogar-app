"""create suggestions

Revision ID: 7c8f44f895f3
Revises: 2c9d230b93c9
Create Date: 2026-12-17 02:58:06.231700+00:00

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "7c8f44f895f3"
down_revision: str | None = "2c9d230b93c9"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "suggestions",
        sa.Column("household_id", sa.Uuid(), nullable=False),
        sa.Column(
            "status",
            sa.Enum(
                "pending_agreement",
                "pending_approval",
                "approved",
                "rejected",
                "dismissed",
                "obsolete",
                name="suggestion_status",
            ),
            nullable=False,
        ),
        sa.Column("summary", sa.String(length=200), nullable=False),
        sa.Column("factors", sa.JSON(), nullable=False),
        sa.Column("task_id", sa.Uuid(), nullable=False),
        sa.Column("participation_id", sa.Uuid(), nullable=False),
        sa.Column("from_user_id", sa.Uuid(), nullable=False),
        sa.Column("to_user_id", sa.Uuid(), nullable=False),
        sa.Column(
            "from_decision",
            sa.Enum("pending", "accepted", "declined", name="agreement_decision"),
            nullable=False,
        ),
        sa.Column("from_decided_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "to_decision",
            sa.Enum("pending", "accepted", "declined", name="agreement_decision"),
            nullable=False,
        ),
        sa.Column("to_decided_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("resolved_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("resolved_by", sa.Uuid(), nullable=True),
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.ForeignKeyConstraint(
            ["from_user_id"],
            ["users.id"],
            name=op.f("fk_suggestions_from_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["household_id"],
            ["households.id"],
            name=op.f("fk_suggestions_household_id_households"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["participation_id"],
            ["task_participations.id"],
            name=op.f("fk_suggestions_participation_id_task_participations"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["resolved_by"],
            ["users.id"],
            name=op.f("fk_suggestions_resolved_by_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["task_id"], ["tasks.id"], name=op.f("fk_suggestions_task_id_tasks"), ondelete="CASCADE"
        ),
        sa.ForeignKeyConstraint(
            ["to_user_id"],
            ["users.id"],
            name=op.f("fk_suggestions_to_user_id_users"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_suggestions")),
    )
    op.create_index(
        "ix_suggestions_household_created",
        "suggestions",
        ["household_id", "created_at", "id"],
        unique=False,
    )
    op.create_index(
        "uq_suggestions_pending_participation",
        "suggestions",
        ["participation_id"],
        unique=True,
        postgresql_where=sa.text("status IN ('pending_agreement', 'pending_approval')"),
    )


def downgrade() -> None:
    op.drop_index(
        "uq_suggestions_pending_participation",
        table_name="suggestions",
        postgresql_where=sa.text("status IN ('pending_agreement', 'pending_approval')"),
    )
    op.drop_index("ix_suggestions_household_created", table_name="suggestions")
    op.drop_table("suggestions")
    for enum_name in ("agreement_decision", "suggestion_status"):
        op.execute(f"DROP TYPE IF EXISTS {enum_name}")
