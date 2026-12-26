"""Initial tenant, identity, client and matter schema."""

import sqlalchemy as sa
from alembic import op

revision = "0001_initial"
down_revision = None
branch_labels = None
depends_on = None


firm_role = sa.Enum(
    "OWNER", "PARTNER", "SENIOR_ASSOCIATE", "ASSOCIATE", "PARALEGAL", "ADMIN", name="firm_role"
)


def upgrade() -> None:
    op.create_table(
        "firms",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column("name", sa.String(200), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_table(
        "users",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column(
            "firm_id", sa.String(36), sa.ForeignKey("firms.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column("full_name", sa.String(160), nullable=False),
        sa.Column("email", sa.String(320), nullable=False),
        sa.Column("password_hash", sa.String(256), nullable=False),
        sa.Column("role", firm_role, nullable=False),
        sa.Column("is_active", sa.Boolean(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("email", name="uq_user_email"),
    )
    op.create_index("ix_users_firm_id", "users", ["firm_id"])
    op.create_index("ix_users_email", "users", ["email"])
    op.create_table(
        "clients",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column(
            "firm_id", sa.String(36), sa.ForeignKey("firms.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column("name", sa.String(200), nullable=False),
        sa.Column("email", sa.String(320)),
        sa.Column("phone", sa.String(40)),
        sa.Column("notes", sa.Text()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("firm_id", "email", name="uq_client_firm_email"),
    )
    op.create_index("ix_clients_firm_id", "clients", ["firm_id"])
    op.create_table(
        "matters",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column(
            "firm_id", sa.String(36), sa.ForeignKey("firms.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "client_id",
            sa.String(36),
            sa.ForeignKey("clients.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("title", sa.String(240), nullable=False),
        sa.Column("court", sa.String(240)),
        sa.Column("case_number", sa.String(100)),
        sa.Column("matter_type", sa.String(80)),
        sa.Column("status", sa.String(40), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_matters_firm_id", "matters", ["firm_id"])
    op.create_index("ix_matters_client_id", "matters", ["client_id"])
    op.create_table(
        "audit_events",
        sa.Column("id", sa.String(36), primary_key=True),
        sa.Column(
            "firm_id", sa.String(36), sa.ForeignKey("firms.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column("actor_id", sa.String(36), sa.ForeignKey("users.id", ondelete="SET NULL")),
        sa.Column("action", sa.String(100), nullable=False),
        sa.Column("resource_type", sa.String(80), nullable=False),
        sa.Column("resource_id", sa.String(36)),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_audit_events_firm_id", "audit_events", ["firm_id"])


def downgrade() -> None:
    op.drop_index("ix_audit_events_firm_id", table_name="audit_events")
    op.drop_table("audit_events")
    op.drop_index("ix_matters_client_id", table_name="matters")
    op.drop_index("ix_matters_firm_id", table_name="matters")
    op.drop_table("matters")
    op.drop_index("ix_clients_firm_id", table_name="clients")
    op.drop_table("clients")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_index("ix_users_firm_id", table_name="users")
    op.drop_table("users")
    firm_role.drop(op.get_bind(), checkfirst=True)
    op.drop_table("firms")
