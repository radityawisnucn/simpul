.DEFAULT_GOAL := help
COMPOSE_DEV := docker compose -f infra/docker-compose.dev.yml

.PHONY: help generate lint contract-lint test dev-db dev-db-down

help: ## Show this list
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "  %-12s %s\n", $$1, $$2}'

generate: ## Regenerate code from the contract and SQL
	$(MAKE) -C apps/api generate
	cd packages/contract && npm ci --no-fund --no-audit --silent && npx openapi-generator-cli generate -g dart-dio -i openapi.yaml -o ../api_client_dart --additional-properties=pubName=simpul_api > /dev/null
	cd packages/api_client_dart && dart pub get > /dev/null && dart run build_runner build --delete-conflicting-outputs > /dev/null

lint: contract-lint ## Lint contract, API and mobile app
	$(MAKE) -C apps/api lint
	cd apps/mobile && dart format --output=none --set-exit-if-changed lib test && flutter analyze

contract-lint: ## Lint the OpenAPI contract with Redocly
	cd packages/contract && npm ci --no-fund --no-audit --silent && npm run -s lint

test: ## Run API and mobile tests
	$(MAKE) -C apps/api test
	cd apps/mobile && flutter test

dev-db: ## Start local PostgreSQL 16 and wait until it is healthy
	$(COMPOSE_DEV) up -d --wait postgres

dev-db-down: ## Stop local PostgreSQL (data volume is kept)
	$(COMPOSE_DEV) down
