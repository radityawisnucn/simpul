package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func TestGet_ReturnsPostingsAndNoLinks(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	ff := freeFunds(t, pool, user)
	res, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}

	got, err := svc.Get(ctx, user, res.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	want := []ledger.Posting{{AccountID: acc, EnvelopeID: &ff, AmountMinor: 1_000, Currency: "IDR"}}
	if got.Type != "INCOME" || !got.OccurredAt.Equal(now) || got.CreatedAt.IsZero() || !reflect.DeepEqual(got.Postings, want) {
		t.Errorf("detail = %+v", got)
	}
	if got.ReversedAt != nil || got.ReversalOf != nil || got.ReversedBy != nil || got.AmendsID != nil || got.AmendedBy != nil {
		t.Errorf("links = %+v, want none", got)
	}
	for name, ids := range map[string][2]uuid.UUID{"foreign": {other, res.Journal.ID}, "unknown": {user, uuid.New()}} {
		if _, err := svc.Get(ctx, ids[0], ids[1]); !errors.Is(err, ledger.ErrNotFound) {
			t.Errorf("%s: err = %v, want ErrNotFound", name, err)
		}
	}
}
