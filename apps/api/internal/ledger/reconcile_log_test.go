package ledger_test

import (
	"bytes"
	"context"
	"encoding/json"
	"log/slog"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func records(t *testing.T, buf *bytes.Buffer) []map[string]any {
	t.Helper()
	var out []map[string]any
	dec := json.NewDecoder(buf)
	for dec.More() {
		var m map[string]any
		if err := dec.Decode(&m); err != nil {
			t.Fatal(err)
		}
		out = append(out, m)
	}
	return out
}

func TestLogReconcile_LogsDriftAtErrorLevel(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)
	if _, err := svc.Income(context.Background(), user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `UPDATE accounts SET balance_minor = balance_minor + 1 WHERE id = $1`, acc)

	var buf bytes.Buffer
	if err := ledger.LogReconcile(context.Background(), pool, slog.New(slog.NewJSONHandler(&buf, nil))); err != nil {
		t.Fatalf("LogReconcile: %v", err)
	}
	recs := records(t, &buf)
	if len(recs) != 1 || recs[0]["level"] != "ERROR" || recs[0]["msg"] != "reconciliation drift" || recs[0]["invariant"] != "INV-1" {
		t.Fatalf("records = %v", recs)
	}
	if ids, _ := recs[0]["ids"].([]any); len(ids) != 1 || ids[0] != acc.String() {
		t.Fatalf("ids = %v, want [%s]", recs[0]["ids"], acc)
	}
}

func TestLogReconcile_CleanDatabaseLogsInfoOnly(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)
	if _, err := svc.Income(context.Background(), user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatal(err)
	}
	var buf bytes.Buffer
	if err := ledger.LogReconcile(context.Background(), pool, slog.New(slog.NewJSONHandler(&buf, nil))); err != nil {
		t.Fatal(err)
	}
	recs := records(t, &buf)
	if len(recs) != 1 || recs[0]["level"] != "INFO" || recs[0]["msg"] != "reconciliation clean" {
		t.Fatalf("records = %v", recs)
	}
}

func TestService_ReconcileReturnsTheViolations(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)
	if _, err := svc.Income(context.Background(), user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatal(err)
	}
	if got, err := svc.Reconcile(context.Background()); err != nil || len(got) != 0 {
		t.Fatalf("clean: %v, %v", got, err)
	}
	mustExec(t, pool, `UPDATE accounts SET balance_minor = balance_minor + 1 WHERE id = $1`, acc)
	if got, err := svc.Reconcile(context.Background()); err != nil || len(got["INV-1"]) != 1 {
		t.Fatalf("drift: %v, %v", got, err)
	}
}
