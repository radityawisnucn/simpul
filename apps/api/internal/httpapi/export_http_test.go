package httpapi_test

import (
	"encoding/csv"
	"net/http"
	"strings"
	"testing"
)

// FR-SYS-08: the CSV comes after onboarding, as an attachment, with the user's own rows.
func TestExportJournalsCSV(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1/export/journals.csv", "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")

	u := registerUser(t, e, "export@mail.com")
	wantProblem(t, u.call(e, http.MethodGet, "/export/journals.csv", ""), http.StatusForbidden, "ONBOARDING_REQUIRED")

	if w := u.call(e, http.MethodPost, "/onboarding/complete", completeBody); w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	w := u.call(e, http.MethodGet, "/export/journals.csv", "")
	if w.Code != http.StatusOK {
		t.Fatalf("export: %d %s", w.Code, w.Body)
	}
	if ct := w.Header().Get("Content-Type"); !strings.HasPrefix(ct, "text/csv") || !strings.Contains(ct, "utf-8") {
		t.Errorf("Content-Type = %q", ct)
	}
	if cd := w.Header().Get("Content-Disposition"); !strings.HasPrefix(cd, `attachment; filename="simpul-journals-`) || !strings.HasSuffix(cd, `.csv"`) {
		t.Errorf("Content-Disposition = %q", cd)
	}
	rows, err := csv.NewReader(strings.NewReader(w.Body.String())).ReadAll()
	if err != nil {
		t.Fatalf("not CSV: %v\n%s", err, w.Body)
	}
	// The spec example opens two funded accounts and allocates: the header plus its postings.
	if len(rows) < 3 || rows[0][0] != "journal_id" {
		t.Errorf("rows = %d, first %v", len(rows), rows[0])
	}
}
