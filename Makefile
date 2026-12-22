.DEFAULT_GOAL := help
COMPOSE_DEV := docker compose -f infra/docker-compose.dev.yml
COMPOSE_LOCAL := docker compose -f infra/docker-compose.yml -p simpul-local --env-file infra/.env

.PHONY: help generate spec sync-main check-numbers check-scripts lint contract-lint test dev-db dev-db-down infra-test stack-up stack-down

help: ## Show this list
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "  %-12s %s\n", $$1, $$2}'

generate: ## Regenerate code from the contract and SQL
	$(MAKE) -C apps/api generate
	cd packages/contract && npm ci --no-fund --no-audit --silent && npx openapi-generator-cli generate -g dart-dio -i openapi.yaml -o ../api_client_dart --additional-properties=pubName=simpul_api > /dev/null
	cd packages/api_client_dart && dart pub get > /dev/null && dart run build_runner build --delete-conflicting-outputs > /dev/null

spec: ## Rebuild the single-file spec from docs/spec
	{ head -12 docs/SIMPUL-SPEC-v1.0.md; sep=; for f in docs/spec/[0-9]*.md; do printf "$$sep"; sed '1,2d' "$$f"; sep='\n---\n\n'; done; } > spec.tmp && mv spec.tmp docs/SIMPUL-SPEC-v1.0.md

sync-main: ## Merge origin/main into this branch, regenerating generated files
	scripts/sync-main.sh

check-numbers: ## Fail on a duplicate decision id or migration number
	scripts/check-numbers.sh

check-scripts: ## Test the merge helper used by sync-main
	python3 scripts/merge_disjoint_test.py

lint: check-numbers check-scripts contract-lint ## Lint contract, API and mobile app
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

infra-test: ## Smoke-test the api image and compose stack, shellcheck the scripts
	bash infra/test/compose_smoke.sh
	docker run --rm -v "$(CURDIR)":/mnt -w /mnt koalaman/shellcheck:v0.10.0 infra/test/*.sh

.PHONY: infra-test-lint infra-test-backup infra-test-deploy

infra-test: infra-test-lint infra-test-backup infra-test-deploy

infra-test-lint: ## Shellcheck the backup and deploy scripts
	docker run --rm -v "$(CURDIR)":/mnt -w /mnt koalaman/shellcheck:v0.10.0 infra/backup/*.sh infra/deploy/*.sh infra/test/stubs/*

infra-test-backup: ## Test backup, pruning and the restore drill (age and rclone stubbed)
	bash infra/test/backup_test.sh

infra-test-deploy: ## Test the deployer and its rollback with local images
	bash infra/test/deploy_test.sh

stack-up: ## Run the production-like stack locally (api on 127.0.0.1:18080)
	@test -f infra/.env || { cp infra/.env.example infra/.env; echo "created infra/.env: set POSTGRES_PASSWORD, JWT_SECRET and CARD_ENC_KEY"; }
	docker build -q -t simpul-api:local apps/api
	$(COMPOSE_LOCAL) up -d --wait
	@# The api has no compose healthcheck (distroless has no curl), so --wait only means "running".
	@addr=$$($(COMPOSE_LOCAL) port api 8080); for i in $$(seq 30); do \
		curl -fsS "http://$$addr/api/v1/health/ready" >/dev/null 2>&1 && { echo "api ready on http://$$addr"; exit 0; }; sleep 1; \
	done; $(COMPOSE_LOCAL) logs api; echo "api not ready within 30s"; exit 1

stack-down: ## Stop the local stack (data volume is kept)
	$(COMPOSE_LOCAL) down
