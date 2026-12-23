---
name: appfactory-typescript
description: Implement or review React and TypeScript frontends in AppFactory applications, including TypeSpec contracts, typed API clients, TanStack Query, Vite, and feature structure.
---

# TypeScript frontend conventions

Use strict TypeScript with Vite, React, and npm lockfiles. Use `npm ci` for repeatable installs. Run `npm --prefix front run typecheck` and `npm --prefix front run build` from the generated repository root.

## Project layout

- Put routes and page composition in `front/src/routes`. Use TanStack Router as the default when the application needs client-side routing and preserve direct navigation via the frontend server's Vite build fallback.
- Put components, hooks, query options, and feature-specific types together under `front/src/features/<feature>`. Keep shared components in `front/src/components`, with reusable primitives in `components/ui`.
- Put the typed API client in `front/src/lib/api/client.ts`, generated API types in `front/src/lib/api/generated.ts`, and shared query configuration in `front/src/lib/api` once multiple features need it.
- Use Tailwind CSS v4 via `@tailwindcss/vite`. For shared UI primitives, use shadcn/ui and its supported dependencies where needed. Use `clsx` and `tailwind-merge` for composed utility classes and `lucide-react` for icons when needed.

## Contract and data fetching

1. Edit `schema/main.tsp` and related TypeSpec files. Use explicit operation IDs and place business endpoints under `/api/`.
2. Run `make schema-gen`. It emits `schema/openapi.yaml`, the Go server bindings, and TypeScript `paths` and `components` via `openapi-typescript`. Commit regenerated files with the contract.
3. Create the shared client with `openapi-fetch` and `createClient<paths>()`. Use relative paths for same-origin requests. Vite proxies local API traffic to Go. In Cloud Run, the frontend runtime proxies relative API paths to the separately deployed backend.
4. Handle status and response data in typed endpoint functions. Use generated types for request bodies, parameters, and responses. Distinguish expected empty responses such as 204 from unexpected missing data. Let a shared client middleware obtain any authorization token required by the application.
5. Use `@tanstack/react-query` for remote state. Use stable keys that include request parameters, forward the query abort signal, expose loading and error states, and invalidate the relevant keys after successful mutations.

Treat `VITE_*` values as public. Keep server credentials in runtime configuration. Use inferred types or narrow API errors at the boundary before rendering them.
