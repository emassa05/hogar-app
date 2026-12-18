"""add due notice tracking

Revision ID: 2c9d230b93c9
Revises: bebc811bdca5
Create Date: 2026-12-17 02:50:45.476661+00:00

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "2c9d230b93c9"
down_revision: str | None = "bebc811bdca5"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "notification_scans",
        sa.Column("name", sa.String(length=40), nullable=False),
        sa.Column("scanned_until", sa.DateTime(timezone=True), nullable=False),
        sa.PrimaryKeyConstraint("name", name=op.f("pk_notification_scans")),
    )
    op.add_column("notifications", sa.Column("dedup_key", sa.String(length=120), nullable=True))
    op.create_unique_constraint(
        op.f("uq_notifications_user_id_dedup_key"), "notifications", ["user_id", "dedup_key"]
    )


def downgrade() -> None:
    op.drop_constraint(op.f("uq_notifications_user_id_dedup_key"), "notifications", type_="unique")
    op.drop_column("notifications", "dedup_key")
    op.drop_table("notification_scans")
