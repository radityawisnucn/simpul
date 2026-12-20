package httpapi_test

import (
	"context"
	"net/http"
	"strings"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
)

func makeRole(t *testing.T, e *authEnv, u acctUser, role string) {
	t.Helper()
	if _, err := e.pool.Exec(context.Background(), `UPDATE users SET role = $2 WHERE id = $1`, u.id, role); err != nil {
		t.Fatal(err)
	}
}

// Review focus: only ADMIN may run it; a missing token is 401 and any other role 403.
func TestAdminReconcile_Roles(t *testing.T) {
	e := newAuthEnv(t, false)
	const path = "/api/v1/admin/reconcile"
	wantProblem(t, send(e.r, http.MethodPost, path, "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")

	user := registerUser(t, e, "user@mail.com")
	wantProblem(t, user.callWithoutKey(e, http.MethodPost, "/admin/reconcile", ""), http.StatusForbidden, "FORBIDDEN")

	demo := registerUser(t, e, "demo@mail.com")
	makeRole(t, e, demo, "DEMO")
	wantProblem(t, demo.callWithoutKey(e, http.MethodPost, "/admin/reconcile", ""), http.StatusForbidden, "FORBIDDEN")

	admin := registerUser(t, e, "admin@mail.com") // not onboarded: operators do not need a workspace
	makeRole(t, e, admin, "ADMIN")
	w := admin.callWithoutKey(e, http.MethodPost, "/admin/reconcile", "")
	if w.Code != http.StatusOK {
		t.Fatalf("admin: %d %s", w.Code, w.Body)
	}
	body := decode(t, w)
	if body["ok"] != true || len(body["violations"].(map[string]any)) != 0 {
		t.Fatalf("body = %v, want ok with empty violations", body)
	}
}

func TestAdminReconcile_ReportsDriftWith200(t *testing.T) {
	e := newAuthEnv(t, false)
	owner := onboardedUser(t, e, "owner@mail.com")
	wallet := createWallet(t, e, owner, walletBody)
	if _, err := e.pool.Exec(context.Background(), `UPDATE accounts SET balance_minor = balance_minor + 7 WHERE id = $1`, wallet["id"]); err != nil {
		t.Fatal(err)
	}
	admin := registerUser(t, e, "admin@mail.com")
	makeRole(t, e, admin, "ADMIN")

	w := admin.callWithoutKey(e, http.MethodPost, "/admin/reconcile", "")
	if w.Code != http.StatusOK {
		t.Fatalf("status %d %s", w.Code, w.Body)
	}
	body := decode(t, w)
	inv1, _ := body["violations"].(map[string]any)["INV-1"].([]any)
	if body["ok"] != false || len(inv1) != 1 || inv1[0] != wallet["id"] {
		t.Fatalf("body = %v, want ok=false and INV-1 [%v]", body, wallet["id"])
	}
}

type adminAuth struct{ httpapi.AuthService }

func (adminAuth) Me(context.Context, uuid.UUID) (auth.Profile, error) {
	return auth.Profile{Role: "ADMIN"}, nil
}

type driftReconciler struct{}

func (driftReconciler) Reconcile(context.Context) (map[string][]string, error) {
	return map[string][]string{"INV-1": {"acc-1"}}, nil
}

// FR-SYS-06: any drift is logged at error level, whoever found it.
func TestAdminReconcile_LogsDriftAtErrorLevel(t *testing.T) {
	var buf syncBuffer
	r := httpapi.NewRouter(httpapi.Deps{
		Logger: debugLogger(&buf), AppOrigin: appOrigin, Ready: func(context.Context) error { return nil },
		Auth: adminAuth{}, Tokens: stubTokens{}, Reconciler: driftReconciler{},
	})
	if w := send(r, http.MethodPost, "/api/v1/admin/reconcile", "", "Authorization", "Bearer user-a"); w.Code != http.StatusOK {
		t.Fatalf("status %d %s", w.Code, w.Body)
	}
	for _, want := range []string{`"level":"ERROR"`, `"msg":"reconciliation drift"`, `"invariant":"INV-1"`, `acc-1`} {
		if !strings.Contains(buf.String(), want) {
			t.Errorf("log lacks %s:\n%s", want, buf.String())
		}
	}
}
