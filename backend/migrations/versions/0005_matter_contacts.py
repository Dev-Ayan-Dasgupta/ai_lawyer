"""Store editable contacts for each matter."""

import sqlalchemy as sa
from alembic import op

revision = "0005_matter_contacts"
down_revision = "0004_story_hearing_details"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "matter_contacts",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column(
            "firm_id", sa.String(36), sa.ForeignKey("firms.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "matter_id", sa.String(36), sa.ForeignKey("matters.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column("kind", sa.String(32), nullable=False),
        sa.Column("name", sa.String(200), nullable=False),
        sa.Column("counsel", sa.String(200)),
        sa.Column("phone", sa.String(40)),
        sa.Column("email", sa.String(320)),
        sa.Column("address", sa.Text()),
        sa.Column("notes", sa.Text()),
        sa.Column("court", sa.String(240)),
        sa.Column("court_room", sa.String(120)),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("matter_id", "kind", name="uq_matter_contact_kind"),
    )
    op.create_index("ix_matter_contacts_firm_id", "matter_contacts", ["firm_id"])
    op.create_index("ix_matter_contacts_matter_id", "matter_contacts", ["matter_id"])


def downgrade() -> None:
    op.drop_index("ix_matter_contacts_matter_id", table_name="matter_contacts")
    op.drop_index("ix_matter_contacts_firm_id", table_name="matter_contacts")
    op.drop_table("matter_contacts")
