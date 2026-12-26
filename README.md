# CounselOS

An early foundation for an AI-native practice management platform for Indian law firms. The initial milestone includes a responsive Flutter workspace and a FastAPI/PostgreSQL API with firm registration, login, team directory, client records, matter records and audit events.

## Run locally

### Database

```sh
docker compose up -d postgres
```

### API

```sh
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -e '.[dev]'
cp .env.example .env
alembic upgrade head
uvicorn app.main:app --reload
```

The API is at `http://localhost:8000`; interactive API docs are at `/docs`. Flutter Web calls can be configured for your local API in the app environment when the API client is enabled.

### Flutter

```sh
flutter pub get
flutter run -d chrome
```

## API surface

- `POST /api/v1/auth/register` creates a firm and owner account atomically.
- `POST /api/v1/auth/login` and `GET /api/v1/auth/me` issue and validate bearer tokens.
- `GET/POST /api/v1/users` list and add firm users (owner/partner only).
- `GET/POST /api/v1/clients` list and create clients within the caller's firm.
- `GET/POST /api/v1/matters` list and create matters; client ownership is checked against the caller's firm.
- `GET /api/v1/health` is a liveness endpoint.

## Architecture decisions

- **Tenant boundary:** `firm_id` is persisted on each tenant-owned row and comes only from the authenticated user, never from request payloads. Every collection query and parent lookup filters on it. PostgreSQL row-level security is a planned defense-in-depth step before production.
- **Identity:** stateless short-lived HS256 access tokens; passwords use salted PBKDF2-HMAC-SHA256. Production should move to managed identity or rotated signing keys and add refresh-token/session revocation.
- **Persistence:** SQLAlchemy 2 models with Alembic-managed schema changes; no runtime `create_all`.
- **Audit:** sensitive create operations append an audit event in the same transaction as the business record.
- **Frontend:** Flutter Web first; Riverpod, GoRouter and Dio are included for the data/state/navigation layers. The current pages are a visual shell with illustrative records; record creation is not wired to the API yet.
- **AI and integrations:** no model calls or external integration claims in this milestone. Add provider-neutral AI and integration ports after core identity and matter workflows are stable. Require explicit approval for external communications and other consequential actions.

## Initial data model

```mermaid
erDiagram
  FIRMS ||--o{ USERS : employs
  FIRMS ||--o{ CLIENTS : owns
  FIRMS ||--o{ MATTERS : owns
  CLIENTS ||--o{ MATTERS : retains
  FIRMS ||--o{ AUDIT_EVENTS : records
  USERS ||--o{ AUDIT_EVENTS : performs
```

Matter-level ACLs, documents, tasks, hearings, billing, workflow definitions/executions and AI provenance are planned additions. Matter ACLs should be enforced centrally before sensitive matter content is introduced.

## Roadmap

1. **Foundation:** firm signup, authentication, roles, firm/team management, clients, matters, audit and dashboard. (Current milestone.)
2. **Matter workspace:** document storage, extraction provenance, tasks, hearing dates and matter-level permissions.
3. **AI workspace:** retrieval from explicitly authorized matter data, citations linked to source documents, provider abstraction, review states and usage audit.
4. **Practice operations:** intake, billing, communication history, calendar and client portal.
5. **Automation:** durable workflow engine with approval steps, execution logs and policy-checked integration interfaces; evaluate Temporal when durable scheduled workflows are in scope.
6. **Integrations:** conventional API and MCP adapters behind the same controlled integration interface.

## Security notes

This is a development foundation, not a production deployment. Set a unique secret, enforce HTTPS, add rate limiting and account recovery, configure secure token storage, encrypt managed backups, add retention/deletion controls, review DPDP obligations, and conduct a security review before using real client data. Legal outputs must remain reviewable and lawyer-approved.
