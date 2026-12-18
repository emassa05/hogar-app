"""merge module heads

Revision ID: bebc811bdca5
Revises: c3f8a6b2d901, 5da03876bd45, 18669af627d6, 3a9ef19f3634, 6d9410dd11dd
Create Date: 2026-12-17 02:33:06.509618+00:00

"""

from collections.abc import Sequence

revision: str = "bebc811bdca5"
down_revision: str | None = (
    "c3f8a6b2d901",
    "5da03876bd45",
    "18669af627d6",
    "3a9ef19f3634",
    "6d9410dd11dd",
)
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    pass


def downgrade() -> None:
    pass
