"""Store type and court details for scheduled hearings."""

import sqlalchemy as sa
from alembic import op

revision = "0004_story_hearing_details"
down_revision = "0003_matter_story_entries"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("matter_story_entries", sa.Column("hearing_type", sa.String(80)))
    op.add_column("matter_story_entries", sa.Column("court", sa.String(240)))


def downgrade() -> None:
    op.drop_column("matter_story_entries", "court")
    op.drop_column("matter_story_entries", "hearing_type")
