// Package idempotency makes a write safe to retry (ADR-0007, BR-13): the key row is written in the
// same transaction as the work, so a crash leaves neither or both.
package idempotency

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// ErrReused means the key was used before for a different request (422 IDEMPOTENCY_KEY_REUSED).
var ErrReused = errors.New("idempotency key reused for another request")

// storedStatus is what the table records for every replay; only 201 responses are stored.
const storedStatus = 201

// Key is the client's Idempotency-Key and the hash of the request it came with.
// The zero Key means "no key": Run then only wraps fn in a transaction.
type Key struct {
	ID   uuid.UUID
	Hash string
}

// Hash covers method, path and the canonical body (BR-13). body is the decoded request, so field
// order and whitespace of the original JSON do not matter.
func Hash(method, path string, body any) (string, error) {
	b, err := json.Marshal(body)
	if err != nil {
		return "", fmt.Errorf("idempotency: hash: %w", err)
	}
	sum := sha256.Sum256([]byte(method + "\n" + path + "\n" + string(b)))
	return hex.EncodeToString(sum[:]), nil
}

// Run runs fn in one transaction. With a key it first waits for any other request with the same
// key, then replays the stored result, rejects a different request, or runs fn and stores its JSON.
func Run[T any](ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, key Key, fn func(q *store.Queries) (T, error)) (T, error) {
	var out T
	err := platform.WithTx(ctx, pool, func(q *store.Queries) error {
		if key.ID == uuid.Nil {
			var err error
			out, err = fn(q)
			return err
		}
		// First lock of the request: every other lock (user, accounts) is taken inside fn.
		if err := q.LockIdempotencyKey(ctx, userID.String()+":"+key.ID.String()); err != nil {
			return fmt.Errorf("lock key: %w", err)
		}
		stored, err := q.GetIdempotencyKey(ctx, store.GetIdempotencyKeyParams{UserID: userID, Key: key.ID})
		switch {
		case err == nil:
			if stored.RequestHash != key.Hash {
				return ErrReused
			}
			return json.Unmarshal(stored.ResponseBody, &out)
		case !errors.Is(err, pgx.ErrNoRows):
			return fmt.Errorf("get key: %w", err)
		}
		if out, err = fn(q); err != nil {
			return err
		}
		body, err := json.Marshal(out)
		if err != nil {
			return fmt.Errorf("encode response: %w", err)
		}
		return q.PutIdempotencyKey(ctx, store.PutIdempotencyKeyParams{
			UserID: userID, Key: key.ID, RequestHash: key.Hash, ResponseStatus: storedStatus, ResponseBody: body,
		})
	})
	if err != nil {
		var zero T
		return zero, err
	}
	return out, nil
}

// Purge deletes the keys older than 24 hours and returns how many (spec 8.6, hourly job).
func Purge(ctx context.Context, pool *pgxpool.Pool) (int64, error) {
	n, err := store.New(pool).DeleteExpiredIdempotencyKeys(ctx)
	if err != nil {
		return 0, fmt.Errorf("idempotency: purge: %w", err)
	}
	return n, nil
}
