// Package testdb gives each test its own migrated PostgreSQL 16 database (D-22: no DB mocks).
package testdb

import (
	"context"
	"fmt"
	"net/url"
	"os"
	"sync"
	"sync/atomic"
	"testing"

	"github.com/jackc/pgx/v5/pgxpool"
	tcpg "github.com/testcontainers/testcontainers-go/modules/postgres"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

const template = "simpul_template"

var (
	once     sync.Once
	baseURL  func(db string) (string, error)
	initErr  error
	external bool
	counter  atomic.Int64
)

// New returns a pool on a fresh database cloned from a migrated template.
// One container serves the whole test binary; Ryuk removes it when the binary exits.
func New(t *testing.T) *pgxpool.Pool {
	t.Helper()
	return create(t, template)
}

// NewEmpty returns a pool on a fresh database with no migrations applied.
func NewEmpty(t *testing.T) *pgxpool.Pool {
	t.Helper()
	return create(t, "template0")
}

func create(t *testing.T, from string) *pgxpool.Pool {
	t.Helper()
	ctx := context.Background()
	once.Do(func() { initErr = start(ctx) })
	if initErr != nil {
		t.Fatalf("testdb: %v", initErr)
	}

	name := fmt.Sprintf("t_%d_%d", os.Getpid(), counter.Add(1))
	admin := mustPool(t, ctx, "postgres")
	if _, err := admin.Exec(ctx, fmt.Sprintf("CREATE DATABASE %s TEMPLATE %s", name, from)); err != nil {
		t.Fatalf("testdb: create %s: %v", name, err)
	}
	admin.Close()
	if external {
		t.Cleanup(func() { dropExternal(name) })
	}
	return mustPool(t, ctx, name)
}

// dropExternal removes a per-test database from the caller's server; it runs after the test pool closed.
func dropExternal(name string) {
	ctx := context.Background()
	admin, err := platform.OpenPool(ctx, mustURL(baseURL("postgres")))
	if err != nil {
		return
	}
	defer admin.Close()
	_, _ = admin.Exec(ctx, "DROP DATABASE IF EXISTS "+name+" WITH (FORCE)")
}

func start(ctx context.Context) error {
	if base := os.Getenv("SIMPUL_TEST_PG_URL"); base != "" {
		return startExternal(ctx, base)
	}
	c, err := tcpg.Run(ctx, "postgres:16-alpine",
		tcpg.WithDatabase(template), tcpg.WithUsername("simpul"), tcpg.WithPassword("simpul"),
		tcpg.BasicWaitStrategies())
	if err != nil {
		return err
	}
	baseURL = func(db string) (string, error) {
		return c.ConnectionString(ctx, "sslmode=disable", "dbname="+db)
	}
	url, err := baseURL(template)
	if err != nil {
		return err
	}
	pool, err := platform.OpenPool(ctx, url)
	if err != nil {
		return err
	}
	defer pool.Close()
	return platform.Migrate(ctx, pool)
}

// startExternal uses a PostgreSQL server the caller already runs (no Docker available). base is a
// superuser URL on any database; the migrated template is created next to it and reused.
func startExternal(ctx context.Context, base string) error {
	u, err := url.Parse(base)
	if err != nil {
		return err
	}
	external = true
	baseURL = func(db string) (string, error) {
		c := *u
		c.Path = "/" + db
		return c.String(), nil
	}
	admin, err := platform.OpenPool(ctx, mustURL(baseURL("postgres")))
	if err != nil {
		return err
	}
	defer admin.Close()
	_, _ = admin.Exec(ctx, "CREATE DATABASE "+template) // already there on a rerun
	pool, err := platform.OpenPool(ctx, mustURL(baseURL(template)))
	if err != nil {
		return err
	}
	defer pool.Close()
	return platform.Migrate(ctx, pool)
}

func mustURL(s string, err error) string {
	if err != nil {
		panic(err)
	}
	return s
}

func mustPool(t *testing.T, ctx context.Context, db string) *pgxpool.Pool {
	t.Helper()
	url, err := baseURL(db)
	if err != nil {
		t.Fatal(err)
	}
	pool, err := platform.OpenPool(ctx, url)
	if err != nil {
		t.Fatalf("testdb: open %s: %v", db, err)
	}
	t.Cleanup(pool.Close)
	return pool
}
