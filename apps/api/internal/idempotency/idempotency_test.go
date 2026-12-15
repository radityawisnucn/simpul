package idempotency_test

import (
	"context"
	"errors"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

type reply struct{ N int }

func newUser(t *testing.T, pool *pgxpool.Pool) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := pool.QueryRow(context.Background(),
		`INSERT INTO users (email, password_hash, display_name) VALUES ($1, 'x', 'T') RETURNING id`,
		uuid.NewString()+"@example.com").Scan(&id)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func keyRows(t *testing.T, pool *pgxpool.Pool, user uuid.UUID) int {
	t.Helper()
	var n int
	if err := pool.QueryRow(context.Background(), `SELECT count(*) FROM idempotency_keys WHERE user_id = $1`, user).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

// hash is a real request hash: the column is char(64), so shorter strings would come back padded.
func hash(t *testing.T, variant string) string {
	t.Helper()
	h, err := idempotency.Hash("POST", "/test", variant)
	if err != nil {
		t.Fatal(err)
	}
	return h
}

// counter returns a fn that reports how many times it ran and what it answered.
func counter() (fn func(*store.Queries) (reply, error), calls *atomic.Int64) {
	calls = new(atomic.Int64)
	return func(*store.Queries) (reply, error) { return reply{N: int(calls.Add(1))}, nil }, calls
}

func TestRun_WithoutKeyJustRuns(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	fn, calls := counter()

	for range 2 {
		if _, err := idempotency.Run(context.Background(), pool, user, idempotency.Key{}, fn); err != nil {
			t.Fatal(err)
		}
	}
	if calls.Load() != 2 || keyRows(t, pool, user) != 0 {
		t.Fatalf("calls=%d rows=%d, want 2 and 0", calls.Load(), keyRows(t, pool, user))
	}
}

func TestRun_ReplaysTheStoredResponse(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	key := idempotency.Key{ID: uuid.New(), Hash: hash(t, "h1")}
	fn, calls := counter()

	first, err := idempotency.Run(context.Background(), pool, user, key, fn)
	if err != nil {
		t.Fatal(err)
	}
	second, err := idempotency.Run(context.Background(), pool, user, key, fn)
	if err != nil {
		t.Fatal(err)
	}
	if first != second || calls.Load() != 1 {
		t.Fatalf("first=%+v second=%+v calls=%d, want equal replies and one call", first, second, calls.Load())
	}
}

func TestRun_SameKeyOtherRequestIsRejected(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	id := uuid.New()
	fn, calls := counter()
	ctx := context.Background()

	if _, err := idempotency.Run(ctx, pool, user, idempotency.Key{ID: id, Hash: hash(t, "h1")}, fn); err != nil {
		t.Fatal(err)
	}
	_, err := idempotency.Run(ctx, pool, user, idempotency.Key{ID: id, Hash: hash(t, "h2")}, fn)
	if !errors.Is(err, idempotency.ErrReused) || calls.Load() != 1 {
		t.Fatalf("err=%v calls=%d, want ErrReused and one call", err, calls.Load())
	}
}

func TestRun_KeysBelongToTheirUser(t *testing.T) {
	pool := testdb.New(t)
	a, b := newUser(t, pool), newUser(t, pool)
	key := idempotency.Key{ID: uuid.New(), Hash: hash(t, "h1")}
	fn, calls := counter()

	for _, u := range []uuid.UUID{a, b} {
		if _, err := idempotency.Run(context.Background(), pool, u, key, fn); err != nil {
			t.Fatal(err)
		}
	}
	if calls.Load() != 2 {
		t.Fatalf("calls=%d, want 2: another user's key must not replay", calls.Load())
	}
}

func TestRun_AFailedRunStoresNothing(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	key := idempotency.Key{ID: uuid.New(), Hash: hash(t, "h1")}
	boom := errors.New("boom")

	_, err := idempotency.Run(context.Background(), pool, user, key, func(*store.Queries) (reply, error) { return reply{}, boom })
	if !errors.Is(err, boom) || keyRows(t, pool, user) != 0 {
		t.Fatalf("err=%v rows=%d, want boom and no row", err, keyRows(t, pool, user))
	}
	fn, calls := counter()
	if _, err := idempotency.Run(context.Background(), pool, user, key, fn); err != nil || calls.Load() != 1 {
		t.Fatalf("retry after failure: err=%v calls=%d", err, calls.Load())
	}
}

// Review focus: a double tap sends the same key twice at once; only one may do the work.
func TestRun_SameKeyAtOnceRunsOnce(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	key := idempotency.Key{ID: uuid.New(), Hash: hash(t, "h1")}
	var calls atomic.Int64
	slow := func(*store.Queries) (reply, error) {
		time.Sleep(100 * time.Millisecond)
		return reply{N: int(calls.Add(1))}, nil
	}

	const workers = 8
	got := make([]reply, workers)
	var wg sync.WaitGroup
	for i := range workers {
		wg.Go(func() {
			r, err := idempotency.Run(context.Background(), pool, user, key, slow)
			if err != nil {
				t.Error(err)
			}
			got[i] = r
		})
	}
	wg.Wait()

	if calls.Load() != 1 {
		t.Fatalf("fn ran %d times, want 1", calls.Load())
	}
	for i, r := range got {
		if r != got[0] {
			t.Fatalf("worker %d got %+v, worker 0 got %+v", i, r, got[0])
		}
	}
}

// BR-13: a key is valid for 24 hours, even if the hourly job has not removed the row yet.
func TestRun_AnExpiredKeyIsIgnored(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	id := uuid.New()
	ctx := context.Background()
	fn, calls := counter()

	if _, err := idempotency.Run(ctx, pool, user, idempotency.Key{ID: id, Hash: hash(t, "old")}, fn); err != nil {
		t.Fatal(err)
	}
	if _, err := pool.Exec(ctx, `UPDATE idempotency_keys SET created_at = now() - interval '25 hours'`); err != nil {
		t.Fatal(err)
	}

	got, err := idempotency.Run(ctx, pool, user, idempotency.Key{ID: id, Hash: hash(t, "new")}, fn)
	if err != nil || got.N != 2 || calls.Load() != 2 {
		t.Fatalf("got=%+v err=%v calls=%d, want a fresh run", got, err, calls.Load())
	}
	var stored string
	if err := pool.QueryRow(ctx, `SELECT request_hash FROM idempotency_keys WHERE key = $1`, id).Scan(&stored); err != nil || stored != hash(t, "new") {
		t.Fatalf("stored hash=%q err=%v, want the new request", stored, err)
	}
}

func TestPurge_DeletesOnlyExpiredKeys(t *testing.T) {
	pool := testdb.New(t)
	user := newUser(t, pool)
	ctx := context.Background()
	fn, _ := counter()
	old, fresh := uuid.New(), uuid.New()
	for _, id := range []uuid.UUID{old, fresh} {
		if _, err := idempotency.Run(ctx, pool, user, idempotency.Key{ID: id, Hash: hash(t, "h")}, fn); err != nil {
			t.Fatal(err)
		}
	}
	if _, err := pool.Exec(ctx, `UPDATE idempotency_keys SET created_at = now() - interval '25 hours' WHERE key = $1`, old); err != nil {
		t.Fatal(err)
	}

	n, err := idempotency.Purge(ctx, pool)
	if err != nil || n != 1 || keyRows(t, pool, user) != 1 {
		t.Fatalf("purged=%d err=%v rows=%d, want 1, nil, 1", n, err, keyRows(t, pool, user))
	}
}

func TestHash(t *testing.T) {
	type body struct {
		A int    `json:"a"`
		B string `json:"b"`
	}
	base, err := idempotency.Hash("POST", "/journals/expense", body{1, "x"})
	if err != nil || len(base) != 64 {
		t.Fatalf("hash=%q err=%v, want 64 hex characters", base, err)
	}
	same, _ := idempotency.Hash("POST", "/journals/expense", body{1, "x"})
	if same != base {
		t.Error("equal requests must hash equal")
	}
	for name, h := range map[string]func() (string, error){
		"method": func() (string, error) { return idempotency.Hash("PUT", "/journals/expense", body{1, "x"}) },
		"path":   func() (string, error) { return idempotency.Hash("POST", "/journals/income", body{1, "x"}) },
		"body":   func() (string, error) { return idempotency.Hash("POST", "/journals/expense", body{2, "x"}) },
	} {
		if got, _ := h(); got == base {
			t.Errorf("a different %s must change the hash", name)
		}
	}
}
