.DEFAULT_GOAL := test
.PHONY: generate lint test run perf-seed perf-explain

generate:
	go tool oapi-codegen -config oapi-codegen.yaml ../../packages/contract/openapi.yaml
	go tool sqlc generate

lint:
	golangci-lint run ./...

# Without Docker, set SIMPUL_TEST_PG_URL (superuser URL of a running local PostgreSQL, e.g.
# postgres://simpul:simpul@localhost:5432/postgres?sslmode=disable) and tests use it instead of testcontainers.
test:
	go test -race ./...

# Loads ../../.env if present; the API itself only reads the process environment.
run:
	set -a; [ -f ../../.env ] && . ../../.env; set +a; go run ./cmd/api

# Perf baseline for ListJournals (issue #23): a throwaway simpul_perf database on the dev container.
perf-seed:
	docker exec simpul-dev-postgres-1 psql -U simpul -d postgres -c 'DROP DATABASE IF EXISTS simpul_perf' -c 'CREATE DATABASE simpul_perf'
	goose -dir db/migrations postgres "postgres://simpul:simpul@localhost:5433/simpul_perf?sslmode=disable" up
	docker exec -i simpul-dev-postgres-1 psql -U simpul -d simpul_perf -X < perf/seed_journals.sql

perf-explain:
	perf/explain.sh
