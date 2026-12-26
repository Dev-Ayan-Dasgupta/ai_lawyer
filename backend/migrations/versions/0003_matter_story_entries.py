"""Persist notes and hearing entries on a matter story."""

import sqlalchemy as sa
from alembic import op

revision = "0003_matter_story_entries"
down_revision = "0002_password_reset_tokens"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "matter_story_entries",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column(
            "firm_id", sa.String(36), sa.ForeignKey("firms.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "matter_id", sa.String(36), sa.ForeignKey("matters.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "created_by", sa.String(36), sa.ForeignKey("users.id", ondelete="SET NULL")
        ),
        sa.Column("kind", sa.String(24), nullable=False),
        sa.Column("title", sa.String(240), nullable=False),
        sa.Column("body", sa.Text()),
        sa.Column("billable", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("event_at", sa.DateTime(timezone=True)),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_matter_story_entries_firm_id", "matter_story_entries", ["firm_id"])
    op.create_index("ix_matter_story_entries_matter_id", "matter_story_entries", ["matter_id"])
    op.create_index("ix_matter_story_entries_kind", "matter_story_entries", ["kind"])


def downgrade() -> None:
    op.drop_index("ix_matter_story_entries_kind", table_name="matter_story_entries")
    op.drop_index("ix_matter_story_entries_matter_id", table_name="matter_story_entries")
    op.drop_index("ix_matter_story_entries_firm_id", table_name="matter_story_entries")
    op.drop_table("matter_story_entries")
