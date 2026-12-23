SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

include infra/make/deploy.mk

OAPI_CODEGEN_VERSION := v2.9.0

.PHONY: help deps schema-gen test run-backend run-front build doctor deploy deploy-backend deploy-front status logs destroy

help:
	@printf '%s\n' 'Independent Cloud Run application repository' '' \
	  'Targets:' \
	  '  make deps        Install frontend and schema dependencies from their lockfiles' \
	  '  make schema-gen  Regenerate OpenAPI, Go server types, and TypeScript API types' \
	  '  make test        Run Go tests and check TypeScript types' \
	  '  make run-backend Start the Go API' \
	  '  make run-front   Start Vite with a proxy to the local API' \
	  '  make build       Build the frontend and compile the Go server' \
	  '  make doctor   Check local prerequisites and this app configuration' \
	  '  make deploy         Build and deploy backend, then frontend' \
	  '  make deploy-backend Build and deploy the Go API' \
	  '  make deploy-front   Build and deploy the frontend using the API URL' \
	  '  make status   Show both Cloud Run services' \
	  '  make logs     Read recent logs from both services' \
	  '  make destroy  Delete both services (keeps Neon and secrets)'

deps:
	npm --prefix schema ci
	npm --prefix front ci

schema-gen:
	npm --prefix schema run openapi:generate
	npm --prefix front run api:generate
	mkdir -p app/internal/api/generated
	cd app && go run github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@$(OAPI_CODEGEN_VERSION) -config ../schema/oapi-codegen.server.yaml ../schema/openapi.yaml

test:
	cd app && go test ./...
	npm --prefix front run typecheck

run-backend:
	cd app && go run ./cmd/server

run-front:
	npm --prefix front run dev

build:
	npm --prefix front run build
	cd app && go build ./...
