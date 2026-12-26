# CounselOS

An early foundation for an AI-native practice management platform for Indian law firms. It includes a responsive Flutter workspace and a FastAPI/PostgreSQL API with firm registration, login, team directory, client records, matter records and audit events.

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

The API is at `http://localhost:8000`; interactive API docs are at `/docs`.

### Flutter

```sh
flutter pub get
flutter run -d chrome
```

If port 5000 is already in use, use the web-server device on another port:

```sh
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 5001
```

Open `http://localhost:5001`. The app uses `http://localhost:8000/api/v1` by default; override it with `--dart-define=API_BASE_URL=http://localhost:8000/api/v1` if needed.

## API surface

- `POST /api/v1/auth/register` creates a firm and owner account atomically.
- `POST /api/v1/auth/login` and `GET /api/v1/auth/me` issue and validate bearer tokens.
- `GET/POST /api/v1/users` list and add firm users (owner/partner only).
- `GET/POST /api/v1/clients` list and create clients within the caller's firm.
- `GET/POST /api/v1/matters` list and create matters; client ownership is checked against the caller's firm.
- `GET /api/v1/matters/{matter_id}` returns matter and linked client details only when the matter belongs to the caller's firm.
- `GET /api/v1/health` is a liveness endpoint.

## Architecture decisions

- **Tenant boundary:** `firm_id` is persisted on each tenant-owned row and comes only from the authenticated user, never from request payloads. Every collection query and parent lookup filters on it. PostgreSQL row-level security is a planned defense-in-depth step before production.
- **Identity:** stateless short-lived HS256 access tokens; passwords use salted PBKDF2-HMAC-SHA256. Production should move to managed identity or rotated signing keys and add refresh-token/session revocation.
- **Persistence:** SQLAlchemy 2 models with Alembic-managed schema changes; no runtime `create_all`.
- **Audit:** sensitive create operations append an audit event in the same transaction as the business record.
- **Frontend:** Flutter Web first, with Riverpod, GoRouter and Dio. Signup/login, client/matter lists and create forms, and dashboard client/matter counts use the API. Matters support search, status filters, list/cards/details views and a matter detail route. Hearing dates and tasks show empty states until those records are implemented.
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

1. **Foundation:** firm signup, authentication, roles, firm/team API, clients, matters, audit and dashboard. (Initial milestone; team management has an API but not a UI.)
2. **Matter workspace:** document storage, extraction provenance, tasks, hearing dates and matter-level permissions.
3. **AI workspace:** retrieval from explicitly authorized matter data, citations linked to source documents, provider abstraction, review states and usage audit.
4. **Practice operations:** intake, billing, communication history, calendar and client portal.
5. **Automation:** durable workflow engine with approval steps, execution logs and policy-checked integration interfaces; evaluate Temporal when durable scheduled workflows are in scope.
6. **Integrations:** conventional API and MCP adapters behind the same controlled integration interface.

## Security notes

This is a development foundation, not a production deployment. Set a unique secret, enforce HTTPS, add rate limiting and account recovery, configure secure token storage, encrypt managed backups, add retention/deletion controls, review DPDP obligations, and conduct a security review before using real client data. Legal outputs must remain reviewable and lawyer-approved.
