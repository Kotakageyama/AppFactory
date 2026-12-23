# __APP_NAME__

This repository owns the `__APP_NAME__-front` and `__APP_NAME__-backend` Cloud Run services. Its operational configuration is in `config/app.yaml`.

## Local development

Install Go 1.26 and Node.js 24.11+ (24.x LTS). From the repository root:

```sh
make deps
make run-backend
```

In another terminal, run `make run-front` and open the URL Vite prints. Vite proxies `/healthz` and `/api/` to Go. To use a different backend port, export the same `PORT` in both terminals.

- `app/cmd/server` wires the Go server. `app/internal/interfaces/http` implements the generated HTTP contract. Put feature logic in `app/internal/domain` and `app/internal/usecase`, and persistence in `app/internal/infra` when those layers are needed.
- `front/src/routes` holds pages and `front/src/lib/api` holds the typed API client. Put new feature code in `front/src/features`.
- `schema/main.tsp` defines the contract. Run `make schema-gen` after editing it and commit the resulting OpenAPI, Go bindings, and TypeScript types together.
- `make test` runs Go tests and TypeScript type checking. See `.agents/skills/` for implementation conventions.

## Cloud Run commands

```sh
make doctor
make deploy
make status
make logs
make destroy
```

`make deploy` submits `app/` and `front/` as separate Cloud Build contexts, publishes both images, and deploys the backend before the frontend. Each context has its own Dockerfile. After the initial deployment, use `make deploy-backend` or `make deploy-front` to rebuild and deploy only that service. The frontend command reads the current backend URL from Cloud Run and sets `BACKEND_URL` at runtime.

The Node.js frontend serves the built React files and forwards `/api/` and `/healthz` to the Go service using its Cloud Run service account's identity. Browser requests stay on the frontend origin. The backend requires Cloud Run IAM authentication and grants the frontend account the invoker role. Only the backend receives `DATABASE_URL` and the configured shared Secret Manager secrets.

Operations require Bash 4+, GNU Make, Python 3.9+, and an authenticated `gcloud` CLI. Deployment also requires Git and a commit (or an explicit `IMAGE_TAG`). Builds run in Cloud Build; local Docker is optional. The initial health check verifies the HTTP process. Apps can use the injected connection when adding a PostgreSQL repository.

## Configuration

`config/app.yaml` is the only operational configuration. Set `cloud_run.allow_unauthenticated` to `false` to require Cloud Run IAM authentication for frontend access. The frontend is public by default. Both services use the configured CPU, memory, and scaling settings. `make deploy IMAGE_TAG=my-tag` overrides only the image tag.

The validator accepts the template's fixed schema: top-level `name`, two-space nested mappings, four-space `common` list entries, simple scalars (optionally single/double quoted), blank lines, and comments. An empty common list is written `common: []`. It rejects unknown/duplicate/missing keys, tabs, invalid names, and unsupported YAML features such as anchors, multiline values, and flow mappings before any cloud operation. Instance limits must be nonnegative with `min_instances <= max_instances`; `max_instances` must be positive. Fractional CPU must be below 1; other Cloud Run resource compatibility constraints are checked by Cloud Run.

If `.factory-state.json` exists, generation is incomplete and cloud commands are blocked. Resume the original `make create` command from App Factory. The state contains resource identifiers and progress only, never credentials.

`make destroy` removes both Cloud Run services. When retiring an app, deliberately remove its Neon project, app-specific Secret Manager secret, runtime service accounts, and unused container images through their consoles/CLIs. Preserve shared API secrets and the shared Artifact Registry. Cloud Run, Cloud Build, image storage, Secret Manager, and Neon may incur charges even when the sample app is idle.
