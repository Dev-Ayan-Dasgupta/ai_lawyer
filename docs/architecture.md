# CounselOS architecture

## Product assessment

The reference product combines India-focused legal research and drafting with case management, hearing awareness, billing and client workflows. The baseline brief extends that into three product pillars: legal intelligence, firm operations and controlled business automation. The first release should prioritize a reliable matter and client system before document-grounded AI or external actions.

## Proposed repository layout

```text
lib/
  main.dart                   Flutter entry point
  app/                        Router, app theme composition and navigation shell
  core/                       Shared colors, layout widgets and formatting helpers
  data/                       API client, DTOs and session storage adapters
  features/
    auth/presentation/        Sign in, registration and password recovery
    dashboard/presentation/   Practice overview
    matters/presentation/     Matter list, detail and create flow
    clients/presentation/     Client list and create flow
    calendar/presentation/    Calendar workspace
    ai/presentation/          AI workspace
backend/app/                  FastAPI routes, schemas, models, auth and settings
backend/migrations/           Alembic environment and versioned migrations
backend/tests/                API and tenant-boundary tests
docs/                         Architecture and implementation decisions
compose.yaml                  Local PostgreSQL service
```

Flutter screens are grouped by product feature. Shared UI belongs in `core/widgets`, app composition and routing belong in `app`, and transport/session code belongs in `data`. Backend integrations should stay behind service interfaces; do not import provider SDKs into matter or workflow business rules.

## Backend

FastAPI owns validation and authorization. SQLAlchemy 2 models persist records, Alembic owns schema evolution, and PostgreSQL is the development and production target. Routers should remain thin: validate input, obtain the authenticated actor, call a service, then serialize the response. Background work and AI jobs should be queued separately from request handling once those capabilities exist.

Current routes cover signup/login, firm member listing/creation, client listing/creation and matter listing/creation. Every tenant query gets its firm id from the verified token and re-checks ownership for referenced records. Do not accept a tenant id from a client as authorization evidence.

## Frontend

Flutter Web is the initial surface. The app uses Material 3, GoRouter for route composition, Riverpod for state and Dio for API requests. Firm signup and login issue bearer tokens; the web client persists session data in browser local storage and revalidates it through `/auth/me` on startup. Client and matter lists/forms, searchable/filterable list/cards/details views, matter details and dashboard client/matter counts are API-backed. Hearing and task panels show empty states until those records are implemented. The next frontend milestone is document storage, hearing/deadline records and team management.

## Data model

```mermaid
erDiagram
  FIRMS ||--o{ USERS : employs
  FIRMS ||--o{ CLIENTS : owns
  FIRMS ||--o{ MATTERS : owns
  CLIENTS ||--o{ MATTERS : retains
  FIRMS ||--o{ AUDIT_EVENTS : records
  USERS ||--o{ AUDIT_EVENTS : performs
```

All tenant rows carry a `firm_id`. Users currently have one firm membership each. If multi-firm identities are needed, extract global users and add a `firm_memberships` table before launch. Add matter assignments and ACL tables before exposing confidential matter content to teams with restricted access. Planned entities include documents, extracted facts with source and verification state, events/hearings, tasks, invoices, communications, workflow definitions/executions and AI runs with source references.

## Tenant isolation and authorization

The initial design uses a shared PostgreSQL schema with `firm_id` columns and mandatory firm-scoped service queries. Database uniqueness constraints protect identity and client constraints. Add PostgreSQL row-level security using a transaction-scoped tenant setting as defense in depth; test tenant boundaries at both API and database layers. Role checks belong in centralized authorization services. Matter-level access is a prerequisite for document and AI access, not an optional UI filter.

## AI orchestration

Keep AI behind a model-neutral gateway with provider adapters, typed requests/results, timeouts, usage accounting and redaction policy. A matter retrieval service should resolve a user's matter permissions before fetching source documents. Responses should retain source IDs, page/paragraph references, extraction timestamps and confidence/verification states. Agents should be narrow tools called by an orchestrator; consequential legal work and external communication use plan, approval, execution and outcome verification. No model may directly issue arbitrary network calls or mark a draft as lawyer-approved.

## MCP and integrations

Define an integration port around capabilities such as `send_message`, `create_calendar_event` and `get_document`. Both MCP adapters and conventional API adapters implement that interface. A policy layer validates tenant, user permission, consent, action scope and approval before a tool executes. Persist redacted execution metadata and outcomes. Never store provider credentials in workflow definitions or send secrets to an LLM.

## Security and privacy

The current API uses salted PBKDF2 password hashes, signed bearer access tokens and audit rows for create operations. Before production: use managed secrets and key rotation, TLS, encrypted storage/backups, rate limits, account recovery, session revocation, strict CORS, malware-scanned uploads, retention/deletion controls, privacy consent records, monitoring and independent security review. Add role and matter authorization to every data access path. Keep generated legal material visibly distinct from reviewed/approved work and preserve verifiable source references.

## Roadmap and trade-offs

1. Complete Phase 1 UX: login/registration, team invite flow, real client/matter forms, dashboard queries and matter ACLs.
2. Add task/hearing records and secure document uploads with provenance.
3. Add retrieval and document Q&A with citation/source review; only then add drafting.
4. Add intake, billing and client-facing communication history.
5. Add a workflow service with approval steps and append-only execution history. Evaluate Temporal when delayed, retryable multi-day workflows are required; avoid adopting it before those durability needs are real.
6. Add MCP and conventional provider adapters behind the same policy-checked ports.

For the initial team size and feature scope, a modular FastAPI service with PostgreSQL is simpler to operate than microservices. Keep workflow and AI boundaries explicit in code so they can be extracted if throughput or deployment isolation later requires it.
