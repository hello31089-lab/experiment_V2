# ArtConnect Backend

Backend API for ArtConnect.

## Stack

- Python 3.11+
- uv
- FastAPI
- SQLModel
- PostgreSQL in Docker
- MinIO/S3-compatible object storage for uploaded media

## Project Structure

```text
backend/
  .github/workflows/   CI/CD workflows
  src/artconnect/
    api/                API routing layer
      v1/               versioned API modules for future endpoints
    core/               application-level configuration and shared utilities
    db/                 database setup and session management
    integrations/       external services and provider adapters
    models/             SQLModel entities
    repositories/       database access layer
    schemas/            request and response contracts
    services/           business logic
    main.py             FastAPI application factory and healthcheck
  docs/                 project documentation
  migrations/           Alembic database migrations
  tests/                tests added together with endpoints
  docker-compose.yml    local PostgreSQL service
```

## Setup

```bash
uv sync --group dev
cp .env.example .env
docker compose up -d db minio
DATABASE_URL=postgresql+psycopg://artconnect:artconnect@localhost:5432/artconnect uv run alembic upgrade head
```

If you want article cards to open the Flutter web app directly, set
`ARTCONNECT_WEB_BASE_URL` to the frontend address, for example
`http://127.0.0.1:3000`.

## Local Run

```bash
uv run uvicorn artconnect.main:app --reload
```

Healthcheck:

```bash
curl http://127.0.0.1:8000/health
```

Available demo API endpoints:

```bash
curl http://127.0.0.1:8000/api/together
curl http://127.0.0.1:8000/api/profile
curl http://127.0.0.1:8000/api/gallery
```

Media uploads use S3-compatible storage. For local development the bundled
MinIO service listens on `http://127.0.0.1:9000` and stores objects in the
`artconnect-media` bucket by default.

## Docker

From the repository root:

```bash
docker compose up -d --build
```

The backend image is built from `backend/Dockerfile` and listens on port `8000`.
Database migrations are applied by the root `migrate` compose service before the
backend starts.

Manual migration commands:

```bash
DATABASE_URL=postgresql+psycopg://artconnect:artconnect@localhost:5432/artconnect uv run alembic upgrade head
DATABASE_URL=postgresql+psycopg://artconnect:artconnect@localhost:5432/artconnect uv run alembic downgrade -1
```

## Checks

```bash
uv run ruff check .
uv run pytest
```
