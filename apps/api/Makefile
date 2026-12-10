.DEFAULT_GOAL := test
.PHONY: generate lint test run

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
