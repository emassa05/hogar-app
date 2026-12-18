"""add user border color

Revision ID: 308ec68c9363
Revises: 4e1b7a90c5d2
Create Date: 2026-12-18 02:26:30.593573+00:00

"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "308ec68c9363"
down_revision: str | None = "4e1b7a90c5d2"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "users",
        sa.Column(
            "border_color",
            sa.Enum(
                "indigo",
                "green",
                "peach",
                "yellow",
                "sky",
                "pink",
                name="avatar",
                native_enum=False,
            ),
            nullable=True,
        ),
    )


def downgrade() -> None:
    op.drop_column("users", "border_color")
