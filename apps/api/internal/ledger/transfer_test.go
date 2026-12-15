package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func envTransfer(account, from, to uuid.UUID, amount int64) ledger.EnvelopeTransferInput {
	return ledger.EnvelopeTransferInput{AccountID: account, FromEnvelopeID: from, ToEnvelopeID: to, AmountMinor: amount, OccurredAt: now}
}

func TestEnvelopeTransfer_MovesBetweenCellsAndKeepsTheBalance(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 600_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(acc, ff, food, 200_000))
	if err != nil {
		t.Fatal(err)
	}

	if res.Journal.Type != "ENVELOPE_TRANSFER" {
		t.Errorf("type = %s", res.Journal.Type)
	}
	wantPostings := []ledger.Posting{
		{AccountID: acc, EnvelopeID: &ff, AmountMinor: -200_000, Currency: "IDR"},
		{AccountID: acc, EnvelopeID: &food, AmountMinor: 200_000, Currency: "IDR"},
	}
	if !reflect.DeepEqual(res.Journal.Postings, wantPostings) {
		t.Errorf("postings = %+v, want %+v", res.Journal.Postings, wantPostings)
	}
	if !reflect.DeepEqual(res.Accounts, []ledger.AccountBalance{{ID: acc, BalanceMinor: 600_000}}) {
		t.Errorf("accounts = %+v", res.Accounts)
	}
	if len(res.Cells) != 2 || res.Cells[0].EnvelopeID != ff || res.Cells[0].BalanceMinor != 400_000 ||
		res.Cells[1].EnvelopeID != food || res.Cells[1].BalanceMinor != 200_000 {
		t.Errorf("cells = %+v", res.Cells)
	}
	if len(res.Warnings) != 0 || res.Warnings == nil {
		t.Errorf("warnings = %#v, want an empty list", res.Warnings)
	}
	if cell(t, pool, acc, ff) != 400_000 || cell(t, pool, acc, food) != 200_000 || balance(t, pool, acc) != 600_000 {
		t.Error("database does not match the result")
	}
	wantClean(t, pool)
}

func TestEnvelopeTransfer_OverdrawnSourceCellWarns(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, savings := newEnvelope(t, pool, user), newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(acc, food, savings, 150_000))
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("warnings = %v", res.Warnings)
	}
	if cell(t, pool, acc, food) != -150_000 || balance(t, pool, acc) != 100_000 {
		t.Error("cell or balance wrong")
	}
	wantClean(t, pool)
}

func TestEnvelopeTransfer_Rejects(t *testing.T) {
	svc, pool := setup(t)
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc, tracking := newAccount(t, pool, user, true), newAccount(t, pool, user, false)
	wallet := newAccount(t, pool, user, true)
	newPocket(t, pool, user, wallet)
	food, archived, foreign := newEnvelope(t, pool, user), newEnvelope(t, pool, user), newEnvelope(t, pool, other)
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, archived)

	tests := []struct {
		name string
		in   ledger.EnvelopeTransferInput
		want error
	}{
		{"same envelope", envTransfer(acc, food, food, 1_000), ledger.ErrSameSourceAndTarget},
		{"tracking account", envTransfer(tracking, food, archived, 1_000), ledger.ErrEnvelopeNotAllowed},
		{"archived target", envTransfer(acc, food, archived, 1_000), ledger.ErrArchived},
		{"foreign envelope", envTransfer(acc, food, foreign, 1_000), ledger.ErrNotFound},
		{"wallet with pockets", envTransfer(wallet, food, freeFunds(t, pool, user), 1_000), ledger.ErrAccountHasPockets},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if _, err := svc.EnvelopeTransfer(context.Background(), user, noKey, tt.in); !errors.Is(err, tt.want) {
				t.Errorf("err = %v, want %v", err, tt.want)
			}
		})
	}
	t.Run("zero amount", func(t *testing.T) {
		_, err := svc.EnvelopeTransfer(context.Background(), user, noKey, envTransfer(acc, food, freeFunds(t, pool, user), 0))
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "amountMinor", Code: "INVALID"}) {
			t.Errorf("err = %v", err)
		}
	})
	if n := journals(t, pool, user); n != 0 {
		t.Errorf("journals = %d, want 0", n)
	}
	wantClean(t, pool)
}
