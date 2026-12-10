"""create tasks tables

Revision ID: 56a906b01095
Revises: 3f570a949faf
Create Date: 2026-12-10 03:39:17.865741+00:00

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "56a906b01095"
down_revision: str | None = "3f570a949faf"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "tasks",
        sa.Column("household_id", sa.Uuid(), nullable=False),
        sa.Column("title", sa.String(length=80), nullable=False),
        sa.Column("description", sa.String(length=500), nullable=True),
        sa.Column("category_key", sa.String(length=40), nullable=False),
        sa.Column("activity_key", sa.String(length=40), nullable=True),
        sa.Column("due_date", sa.Date(), nullable=False),
        sa.Column("due_time", sa.Time(), nullable=True),
        sa.Column("estimated_duration_minutes", sa.SmallInteger(), nullable=False),
        sa.Column("effort", sa.SmallInteger(), nullable=False),
        sa.Column("mental_load", sa.SmallInteger(), nullable=False),
        sa.Column(
            "priority", sa.Enum("low", "medium", "high", name="task_priority"), nullable=False
        ),
        sa.Column("kind", sa.Enum("individual", "shared", name="task_kind"), nullable=False),
        sa.Column(
            "origin",
            sa.Enum("manual", "routine", "template", "unplanned", name="task_origin"),
            nullable=False,
        ),
        sa.Column("routine_id", sa.Uuid(), nullable=True),
        sa.Column("performed_on", sa.Date(), nullable=True),
        sa.Column("created_by", sa.Uuid(), nullable=False),
        sa.Column("completed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("deleted_at", sa.DateTime(timezone=True), nullable=True),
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
        sa.CheckConstraint("effort BETWEEN 1 AND 5", name=op.f("ck_tasks_effort_range")),
        sa.CheckConstraint(
            "estimated_duration_minutes BETWEEN 1 AND 1440",
            name=op.f("ck_tasks_estimated_duration_range"),
        ),
        sa.CheckConstraint("mental_load BETWEEN 1 AND 5", name=op.f("ck_tasks_mental_load_range")),
        sa.ForeignKeyConstraint(
            ["created_by"], ["users.id"], name=op.f("fk_tasks_created_by_users"), ondelete="CASCADE"
        ),
        sa.ForeignKeyConstraint(
            ["household_id"],
            ["households.id"],
            name=op.f("fk_tasks_household_id_households"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_tasks")),
    )
    op.create_index(
        "ix_tasks_household_due", "tasks", ["household_id", "due_date", "due_time"], unique=False
    )
    op.create_index(op.f("ix_tasks_routine_id"), "tasks", ["routine_id"], unique=False)
    op.create_table(
        "task_events",
        sa.Column("task_id", sa.Uuid(), nullable=False),
        sa.Column("household_id", sa.Uuid(), nullable=False),
        sa.Column(
            "type",
            sa.Enum(
                "created",
                "updated",
                "assigned",
                "taken",
                "released",
                "completed",
                "swapped",
                "handed_over",
                "deleted",
                "comment_moderated",
                name="task_event_type",
            ),
            nullable=False,
        ),
        sa.Column("actor_id", sa.Uuid(), nullable=True),
        sa.Column("occurred_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("data", sa.JSON(), nullable=False),
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.ForeignKeyConstraint(
            ["actor_id"],
            ["users.id"],
            name=op.f("fk_task_events_actor_id_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["household_id"],
            ["households.id"],
            name=op.f("fk_task_events_household_id_households"),
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["task_id"], ["tasks.id"], name=op.f("fk_task_events_task_id_tasks"), ondelete="CASCADE"
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_task_events")),
    )
    op.create_index(
        op.f("ix_task_events_household_id"), "task_events", ["household_id"], unique=False
    )
    op.create_index(
        "ix_task_events_task_occurred",
        "task_events",
        ["task_id", "occurred_at", "id"],
        unique=False,
    )
    op.create_table(
        "task_participations",
        sa.Column("task_id", sa.Uuid(), nullable=False),
        sa.Column("position", sa.SmallInteger(), nullable=False),
        sa.Column("assignee_id", sa.Uuid(), nullable=True),
        sa.Column("completed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("actual_duration_minutes", sa.SmallInteger(), nullable=True),
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.CheckConstraint(
            "actual_duration_minutes BETWEEN 1 AND 1440",
            name=op.f("ck_task_participations_actual_duration_range"),
        ),
        sa.ForeignKeyConstraint(
            ["assignee_id"],
            ["users.id"],
            name=op.f("fk_task_participations_assignee_id_users"),
            ondelete="SET NULL",
        ),
        sa.ForeignKeyConstraint(
            ["task_id"],
            ["tasks.id"],
            name=op.f("fk_task_participations_task_id_tasks"),
            ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_task_participations")),
    )
    op.create_index(
        op.f("ix_task_participations_assignee_id"),
        "task_participations",
        ["assignee_id"],
        unique=False,
    )
    op.create_index(
        op.f("ix_task_participations_task_id"), "task_participations", ["task_id"], unique=False
    )
    op.create_index(
        "uq_task_participations_assignee",
        "task_participations",
        ["task_id", "assignee_id"],
        unique=True,
        postgresql_where=sa.text("assignee_id IS NOT NULL"),
    )


def downgrade() -> None:
    op.drop_index(
        "uq_task_participations_assignee",
        table_name="task_participations",
        postgresql_where=sa.text("assignee_id IS NOT NULL"),
    )
    op.drop_index(op.f("ix_task_participations_task_id"), table_name="task_participations")
    op.drop_index(op.f("ix_task_participations_assignee_id"), table_name="task_participations")
    op.drop_table("task_participations")
    op.drop_index("ix_task_events_task_occurred", table_name="task_events")
    op.drop_index(op.f("ix_task_events_household_id"), table_name="task_events")
    op.drop_table("task_events")
    op.drop_index(op.f("ix_tasks_routine_id"), table_name="tasks")
    op.drop_index("ix_tasks_household_due", table_name="tasks")
    op.drop_table("tasks")
    for enum_name in ("task_priority", "task_kind", "task_origin", "task_event_type"):
        op.execute(f"DROP TYPE IF EXISTS {enum_name}")
