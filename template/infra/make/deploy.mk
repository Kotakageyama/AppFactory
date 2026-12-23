SHELL := /usr/bin/env bash

deploy: deploy-backend
	@bash infra/scripts/cloud-run.sh deploy-front

doctor deploy-backend deploy-front status logs destroy:
	@bash infra/scripts/cloud-run.sh $@
