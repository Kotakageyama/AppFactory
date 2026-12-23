# Repository conventions

- Keep `config/app.yaml` as the source of truth for this application's Cloud Run configuration.
- Do not commit production credentials or copy shared GCP secrets into app-specific secrets.
- Runtime database access uses the `database_secret` named in `config/app.yaml`.
- Build and deploy the frontend and backend as separate images and Cloud Run services from this repository. The Go backend owns Secret Manager access.
- Use `.agents/skills/appfactory-go/SKILL.md` for Go changes and `.agents/skills/appfactory-typescript/SKILL.md` for frontend and API contract changes.
- Edit `schema/main.tsp` for API contract changes and commit the outputs of `make schema-gen` with the source.
- Read the app's injected database connection from `DATABASE_URL` when implementing persistence.
