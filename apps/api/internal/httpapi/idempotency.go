package httpapi

import (
	"errors"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
)

// errKeyRequired is the 428 of a journal-creating request without an Idempotency-Key (spec 9.1).
var errKeyRequired = errors.New("idempotency key required")

// idempotencyKey reads the header and hashes the decoded request with its method and route (BR-13).
// The binder cannot do it: a missing optional header would pass, and it answers a bad one without a field.
func idempotencyKey(header *IdempotencyKey, method, path string, body any) (idempotency.Key, error) {
	if header == nil || *header == "" {
		return idempotency.Key{}, errKeyRequired
	}
	id, err := uuid.Parse(*header)
	if err != nil {
		return idempotency.Key{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "Idempotency-Key", Code: "INVALID"}}}
	}
	hash, err := idempotency.Hash(method, path, body)
	if err != nil {
		return idempotency.Key{}, err
	}
	return idempotency.Key{ID: id, Hash: hash}, nil
}
