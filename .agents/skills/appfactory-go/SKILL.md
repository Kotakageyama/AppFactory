---
name: appfactory-go
description: Implement or review Go backends in AppFactory applications, including DDD boundaries, TypeSpec HTTP handlers, PostgreSQL repositories, transactions, and tests.
---

# Go backend conventions

Keep the Go module in `app/`. Use the Go version in `app/go.mod` and its matching Docker build image. Format with `gofmt` and use `goimports` when organizing imports. Group standard library, third-party, and module imports in that order.

## Layer placement

| Path under `app/` | Responsibility |
| --- | --- |
| `cmd/server` | Load configuration, construct adapters and use cases, register the HTTP server, and manage shutdown. |
| `internal/domain/<context>` | Business entities, value objects, invariant checks, domain errors, and repository interfaces expressed in domain types. |
| `internal/usecase` | Orchestrate domain operations and repositories, enforce workflow policies, and own application transaction boundaries. |
| `internal/interfaces/http` | Map OpenAPI requests and responses, translate errors into status codes, and handle HTTP middleware. |
| `internal/api/generated` | Generated oapi-codegen server bindings and transport DTOs. |
| `internal/infra/postgres` | Implement repository interfaces and map between domain models and database rows. |
| `internal/infra/db` | Hold `schema.sql`, `sqlc/queries/*.sql`, and generated `sqlcgen/` output. |
| `internal/config` | Validate environment configuration as soon as the application needs it. |
| `cmd/migrate` | Provide an explicit migration entry point when the application stores data. |

Introduce each package when a feature requires it. Keep imports pointed inward. Domain and use-case APIs should use Go and domain types. Keep generated DTOs, HTTP types, sqlc rows, and driver types at their respective boundaries.

## Standard tools and packages

- Use `net/http` with oapi-codegen's standard HTTP and strict server bindings. Define API changes in `schema/main.tsp`, then run `make schema-gen` and implement the generated interface. Keep business behavior in use cases.
- Use `github.com/jackc/pgx/v5/pgxpool` with PostgreSQL and sqlc configured for `pgx/v5`. Pin the sqlc version when introducing it and expose `make sqlc-gen`. Keep handwritten queries under `internal/infra/db/sqlc/queries` and regenerate after changing queries or schema.
- Use an explicit migration command for persistent apps. When adopting sqldef, review the dry run and apply the accepted schema through `cmd/migrate`. Run migrations as a separate step from startup.
- Use `log/slog` for structured logging. Use `github.com/google/uuid` where the domain uses UUIDs. Add SDKs and authorization dependencies when an integration calls for them.
- Read `DATABASE_URL` from runtime configuration in apps that use PostgreSQL. Use local test database credentials for development and the configured Secret Manager reference for Cloud Run.

## Implementation and checks

Pass `context.Context` from handlers through use cases to database calls. Wrap errors with operational context and `%w`. Translate identifiable domain errors at the transport boundary with `errors.Is` or `errors.As`. For multi-write use cases, let the use case choose the transaction boundary and let the Postgres adapter implement begin, commit, and rollback. Ensure every query in that unit of work uses the same transaction.

Place table-driven tests beside the relevant packages. Use repository doubles for use-case tests and a disposable local PostgreSQL instance for persistence tests. Run `cd app && go test ./...` or the generated repository's `make test`. Commit each source change together with its regenerated artifacts.
