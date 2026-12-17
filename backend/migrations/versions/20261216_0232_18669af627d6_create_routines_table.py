"""create routines table

Revision ID: 18669af627d6
Revises: 56a906b01095
Create Date: 2026-12-16 02:32:22.029836+00:00

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "18669af627d6"
down_revision: str | None = "56a906b01095"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "routines",
        sa.Column("household_id", sa.Uuid(), nullable=False),
        sa.Column("title", sa.String(length=80), nullable=False),
        sa.Column("description", sa.String(length=500), nullable=True),
        sa.Column("category_key", sa.String(length=40), nullable=False),
        sa.Column("activity_key", sa.String(length=40), nullable=True),
        sa.Column("due_time", sa.Time(), nullable=True),
        sa.Column("estimated_duration_minutes", sa.SmallInteger(), nullable=False),
        sa.Column("effort", sa.SmallInteger(), nullable=False),
        sa.Column("mental_load", sa.SmallInteger(), nullable=False),
        sa.Column(
            "priority",
            postgresql.ENUM("low", "medium", "high", name="task_priority", create_type=False),
            nullable=False,
        ),
        sa.Column(
            "frequency",
            sa.Enum("daily", "weekly", "monthly", "interval", name="routine_frequency"),
            nullable=False,
        ),
        sa.Column("weekdays", postgresql.ARRAY(sa.SmallInteger()), nullable=True),
        sa.Column("day_of_month", sa.SmallInteger(), nullable=True),
        sa.Column("interval_days", sa.SmallInteger(), nullable=True),
        sa.Column("starts_on", sa.Date(), nullable=False),
        sa.Column("ends_on", sa.Date(), nullable=True),
        sa.Column(
            "assignment_mode",
            sa.Enum("fixed", "rotating", "free", name="routine_assignment_mode"),
            nullable=False,
        ),
        sa.Column("member_ids", postgresql.ARRAY(sa.Uuid()), nullable=False),
        sa.Column("next_turn", sa.SmallInteger(), nullable=False),
        sa.Column("generated_until", sa.Date(), nullable=True),
        sa.Column("created_by", sa.Uuid(), nullable=False),
        sa.Column("ended_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("version", sa.Integer(), nullable=False),
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint("effort BETWEEN 1 AND 5", name=op.f("ck_routines_effort_range")),
        sa.CheckConstraint(
            "ends_on IS NULL OR ends_on >= starts_on", name=op.f("ck_routines_period_order")
        ),
        sa.CheckConstraint(
            "estimated_duration_minutes BETWEEN 1 AND 1440",
            name=op.f("ck_routines_estimated_duration_range"),
        ),
        sa.CheckConstraint(
            "mental_load BETWEEN 1 AND 5", name=op.f("ck_routines_mental_load_range")
        ),
        sa.ForeignKeyConstraint(
            ["created_by"],
            ["users.id"],
            name=op.f("fk_routines_created_by_users"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["household_id"],
            ["households.id"],
            name=op.f("fk_routines_household_id_households"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_routines")),
    )
    op.create_index(op.f("ix_routines_household_id"), "routines", ["household_id"], unique=False)


def downgrade() -> None:
    op.drop_index(op.f("ix_routines_household_id"), table_name="routines")
    op.drop_table("routines")
    sa.Enum(name="routine_assignment_mode").drop(op.get_bind())
    sa.Enum(name="routine_frequency").drop(op.get_bind())
