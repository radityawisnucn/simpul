package platform_test

import (
	"context"
	"io/fs"
	"testing"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	"github.com/radityawisnucn/simpul/apps/api/db"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func freeFunds(t *testing.T, pool *pgxpool.Pool) (names []string) {
	t.Helper()
	rows, err := pool.Query(context.Background(),
		`SELECT name FROM envelopes e JOIN users u ON u.id = e.user_id WHERE e.is_system AND e.kind IS NULL ORDER BY u.created_at`)
	if err != nil {
		t.Fatal(err)
	}
	defer rows.Close()
	for rows.Next() {
		var name string
		if err := rows.Scan(&name); err != nil {
			t.Fatal(err)
		}
		names = append(names, name)
	}
	return names
}

// FR-ENV-01: users from before the migration and every later one get Free Funds, whatever path created them.
func TestMigrate_EveryUserHasFreeFunds(t *testing.T) {
	pool := testdb.NewEmpty(t)
	ctx := context.Background()
	migrations, err := fs.Sub(db.Migrations, "migrations")
	if err != nil {
		t.Fatal(err)
	}
	sqlDB := stdlib.OpenDBFromPool(pool)
	t.Cleanup(func() { _ = sqlDB.Close() })
	provider, err := goose.NewProvider(goose.DialectPostgres, sqlDB, migrations, goose.WithDisableGlobalRegistry(true))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := provider.UpTo(ctx, 4); err != nil {
		t.Fatal(err)
	}
	insert := `INSERT INTO users (email, password_hash, display_name) VALUES ($1, 'x', 'User')`
	if _, err := pool.Exec(ctx, insert, "old@example.com"); err != nil {
		t.Fatal(err)
	}

	if err := platform.Migrate(ctx, pool); err != nil {
		t.Fatal(err)
	}
	if _, err := pool.Exec(ctx, insert, "new@example.com"); err != nil {
		t.Fatal(err)
	}

	got := freeFunds(t, pool)
	if len(got) != 2 || got[0] != "Dana Bebas" || got[1] != "Dana Bebas" {
		t.Fatalf("Free Funds per user = %v, want two of Dana Bebas", got)
	}
}
