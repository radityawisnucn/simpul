.DEFAULT_GOAL := test
.PHONY: generate lint test run

generate:
	go tool oapi-codegen -config oapi-codegen.yaml ../../packages/contract/openapi.yaml
	go tool sqlc generate

lint:
	golangci-lint run ./...

test:
	go test -race ./...

# Loads ../../.env if present; the API itself only reads the process environment.
run:
	set -a; [ -f ../../.env ] && . ../../.env; set +a; go run ./cmd/api
