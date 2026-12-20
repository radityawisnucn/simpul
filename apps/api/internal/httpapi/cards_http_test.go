package httpapi_test

import (
	"bytes"
	"context"
	"fmt"
	"log/slog"
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
)

func testCardCipher(t *testing.T) *card.Cipher {
	t.Helper()
	c, err := card.NewCipher(bytes.Repeat([]byte("k"), 32))
	if err != nil {
		t.Fatal(err)
	}
	return c
}

func cardItems(t *testing.T, e *authEnv, u acctUser) []any {
	t.Helper()
	w := u.call(e, http.MethodGet, "/cards", "")
	if w.Code != http.StatusOK {
		t.Fatalf("list: %d %s", w.Code, w.Body)
	}
	return decode(t, w)["items"].([]any)
}

func TestCardsHTTP_RequireOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "new@example.com")
	wantCode(t, e, u, http.MethodGet, "/cards", "", http.StatusForbidden, "ONBOARDING_REQUIRED")
	wantCode(t, e, u, http.MethodPost, "/cards", `{"name":"a","cardNumber":"1"}`, http.StatusForbidden, "ONBOARDING_REQUIRED")
}

// TC-API-036: a bad EAN13 is 400, a valid card is 201 and its stored bytes are not the plaintext.
func TestCardsHTTP_CreateListPatchDelete(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")
	if n := len(cardItems(t, e, u)); n != 0 {
		t.Fatalf("new user has %d cards", n)
	}

	p := wantCode(t, e, u, http.MethodPost, "/cards",
		`{"name":"Toko","cardNumber":"4006381333932","codeFormat":"EAN13"}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "cardNumber", "INVALID")
	wantCode(t, e, u, http.MethodPost, "/cards", `{"name":"Toko"}`, http.StatusBadRequest, "VALIDATION_FAILED")

	w := u.call(e, http.MethodPost, "/cards", `{"name":" Alfamart ","cardNumber":" 4006381333931 ","codeFormat":"EAN13","color":"#0050A0"}`)
	if w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	b := decode(t, w)
	id := b["id"].(string)
	if b["name"] != "Alfamart" || b["cardNumber"] != "4006381333931" || b["cardNumberLast4"] != "3931" ||
		b["codeFormat"] != "EAN13" || b["color"] != "#0050A0" || b["note"] != nil || b["isFavorite"] != false {
		t.Fatalf("created: %v", b)
	}

	var enc []byte
	if err := e.pool.QueryRow(context.Background(), `SELECT card_number_enc FROM member_cards WHERE id = $1`, id).Scan(&enc); err != nil {
		t.Fatal(err)
	}
	if bytes.Contains(enc, []byte("4006381333931")) {
		t.Fatal("number stored in plaintext")
	}

	w = u.call(e, http.MethodPost, "/cards", `{"name":"Kopi","cardNumber":"abc"}`)
	if w.Code != http.StatusCreated || decode(t, w)["codeFormat"] != "QR" || decode(t, w)["color"] != "#14160F" {
		t.Fatalf("defaults: %d %s", w.Code, w.Body)
	}
	second := decode(t, w)["id"].(string)

	w = u.call(e, http.MethodPatch, "/cards/"+second, `{"isFavorite":true,"note":"member","sortOrder":5}`)
	if w.Code != http.StatusOK || decode(t, w)["isFavorite"] != true || decode(t, w)["note"] != "member" {
		t.Fatalf("patch: %d %s", w.Code, w.Body)
	}
	if items := cardItems(t, e, u); len(items) != 2 || items[0].(map[string]any)["id"] != second {
		t.Fatalf("favorite must come first: %v", items)
	}
	w = u.call(e, http.MethodPatch, "/cards/"+second, `{"note":""}`)
	if w.Code != http.StatusOK || decode(t, w)["note"] != nil {
		t.Fatalf("clear note: %d %s", w.Code, w.Body)
	}
	p = wantCode(t, e, u, http.MethodPatch, "/cards/"+second, `{"codeFormat":"EAN13"}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "cardNumber", "INVALID")

	w = u.call(e, http.MethodDelete, "/cards/"+id, "")
	if w.Code != http.StatusNoContent {
		t.Fatalf("delete: %d %s", w.Code, w.Body)
	}
	wantCode(t, e, u, http.MethodDelete, "/cards/"+id, "", http.StatusNotFound, "NOT_FOUND")
	wantCode(t, e, u, http.MethodPatch, "/cards/"+id, `{"name":"x"}`, http.StatusNotFound, "NOT_FOUND")
	if n := len(cardItems(t, e, u)); n != 1 {
		t.Fatalf("%d cards after delete", n)
	}
}

func TestCardsHTTP_OtherUsersCardIs404(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")
	other := onboardedUser(t, e, "other@example.com")
	w := u.call(e, http.MethodPost, "/cards", `{"name":"Kopi","cardNumber":"123"}`)
	id := decode(t, w)["id"].(string)

	wantCode(t, e, other, http.MethodPatch, "/cards/"+id, `{"name":"x"}`, http.StatusNotFound, "NOT_FOUND")
	wantCode(t, e, other, http.MethodDelete, "/cards/"+id, "", http.StatusNotFound, "NOT_FOUND")
	if n := len(cardItems(t, e, other)); n != 0 {
		t.Fatalf("other user sees %d cards", n)
	}
	if n := len(cardItems(t, e, u)); n != 1 {
		t.Fatalf("owner lost a card: %d", n)
	}
}

func TestCardsHTTP_LimitReached(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")
	for i := range card.LimitUser {
		if w := u.call(e, http.MethodPost, "/cards", fmt.Sprintf(`{"name":"c%d","cardNumber":"1"}`, i)); w.Code != http.StatusCreated {
			t.Fatalf("create %d: %d %s", i, w.Code, w.Body)
		}
	}
	wantCode(t, e, u, http.MethodPost, "/cards", `{"name":"extra","cardNumber":"1"}`, http.StatusConflict, "LIMIT_REACHED")
}

// Spec 11: card numbers never reach the logs, not on success and not on a 500.
func TestCardsHTTP_NumberStaysOutOfLogs(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")
	var logs bytes.Buffer
	log := slog.New(slog.NewJSONHandler(&logs, &slog.HandlerOptions{Level: slog.LevelDebug}))
	clock := func() time.Time { return *e.now }
	r := httpapi.NewRouter(httpapi.Deps{
		Logger: log, AppOrigin: appOrigin, Ready: func(context.Context) error { return nil },
		Auth: auth.NewService(e.pool, e.tokens, clock), Cards: card.NewService(e.pool, testCardCipher(t)), Tokens: e.tokens,
	})
	const number = "SECRET-9876543210"
	hdr := []string{"Authorization", "Bearer " + u.token, "X-Client", "android"}
	if w := send(r, http.MethodPost, "/api/v1/cards", `{"name":"Toko","cardNumber":"`+number+`"}`, hdr...); w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	// Corrupt the stored blob: List fails with a decrypt error and the handler answers 500.
	if _, err := e.pool.Exec(context.Background(), `UPDATE member_cards SET card_number_enc = '\x0102'::bytea WHERE user_id = $1`, u.id); err != nil {
		t.Fatal(err)
	}
	w := send(r, http.MethodGet, "/api/v1/cards", "", hdr...)
	if w.Code != http.StatusInternalServerError || strings.Contains(w.Body.String(), number) {
		t.Fatalf("list: %d %s", w.Code, w.Body)
	}
	if logs.Len() == 0 || strings.Contains(logs.String(), number) || strings.Contains(logs.String(), "9876543210") {
		t.Fatalf("logs empty or leak the number: %s", logs.String())
	}
}
