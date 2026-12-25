package onboarding

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

// ErrNotDemo is a registered user asking for the sample data, which only a demo user gets (FR-ONB-14).
var ErrNotDemo = errors.New("sample data is for demo users")

// Sample sets up a demo user with the sample data and marks them onboarded (FR-ONB-14): the same setup
// as Complete, then one income and four expenses, all through the ledger, and four investments, in the transaction idempotency.Run
// opens, so a failure leaves nothing behind and a retry with the same key answers the stored result.
func (s *Service) Sample(ctx context.Context, userID uuid.UUID, key idempotency.Key) (Result, error) {
	if key.ID == uuid.Nil {
		return Result{}, ErrKeyRequired
	}
	out, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (Result, error) {
		// The lock Complete takes too, so a registered user is refused before anything is written.
		if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
			return Result{}, fmt.Errorf("lock user: %w", err)
		}
		user, err := q.GetUserByID(ctx, userID)
		if err != nil {
			return Result{}, fmt.Errorf("get user: %w", err)
		}
		if !user.IsDemo {
			return Result{}, ErrNotDemo
		}
		now := time.Now()
		p, err := validate(sampleInput(user, now))
		if err != nil {
			return Result{}, err
		}
		res, err := complete(ctx, q, userID, p)
		if err != nil {
			return Result{}, err
		}
		if err := sampleJournals(ctx, q, userID, res, now); err != nil {
			return Result{}, err
		}
		for _, a := range sampleAssets() {
			if _, err := wealth.CreateTx(ctx, q, userID, a); err != nil {
				return Result{}, fmt.Errorf("sample asset %q: %w", a.Name, err)
			}
		}
		return res, nil
	})
	if err != nil {
		return Result{}, fmt.Errorf("onboarding: sample: %w", err)
	}
	return out, nil
}

func i64(v int64) *int64 { return &v }

func yes() *bool { b := true; return &b }

// sampleInput is the setup of the mockups: Jago with two Pockets, BCA and GoPay, six Budgets, money allocated.
// Names are Indonesian whatever the locale, as the mockups are. The profile keeps the user's locale and
// time zone; the income period starts on the 1st of this month.
func sampleInput(u store.User, now time.Time) Input {
	loc, err := time.LoadLocation(u.Timezone)
	if err != nil {
		loc = time.UTC
	}
	local := now.In(loc)
	anchor := time.Date(local.Year(), local.Month(), 1, 0, 0, 0, 0, time.UTC)
	date := func(months int) *time.Time {
		d := time.Date(local.Year(), local.Month()+time.Month(months), local.Day(), 0, 0, 0, 0, time.UTC)
		return &d
	}
	bank := func(ref, code, name, institution, typ string, opening int64) AccountInput {
		return AccountInput{ClientRef: ref, Account: account.CreateInput{
			Name: name, Type: typ, InstitutionCode: &code, InstitutionName: institution,
			Currency: "IDR", IsBudgeted: yes(), OpeningBalanceMinor: opening,
		}}
	}
	pocket := func(ref, parent, name string, opening int64) AccountInput {
		return AccountInput{ClientRef: ref, ParentRef: &parent, Account: account.CreateInput{Name: name, OpeningBalanceMinor: opening}}
	}
	limit := func(ref, name, kind string, limitMinor int64) EnvelopeInput {
		return EnvelopeInput{ClientRef: ref, Envelope: envelope.CreateInput{Name: name, Kind: kind, Period: "MONTHLY", LimitMinor: i64(limitMinor)}}
	}
	goal := func(ref, name string, target int64, by *time.Time) EnvelopeInput {
		return EnvelopeInput{ClientRef: ref, Envelope: envelope.CreateInput{Name: name, Kind: "SAVINGS", TargetMinor: i64(target), TargetDate: by}}
	}
	return Input{
		Profile: Profile{Locale: u.Locale, BaseCurrency: "IDR", Timezone: &u.Timezone, IncomeFrequency: "MONTHLY", IncomeAnchor: &anchor},
		Accounts: []AccountInput{
			bank("jago", "jago", "Utama", "Jago", "BANK", 0),
			pocket("harian", "jago", "Harian", 1_250_000),
			pocket("tabungan", "jago", "Tabungan", 2_000_000),
			bank("bca", "bca", "Gaji", "BCA", "BANK", 800_000),
			bank("gopay", "gopay", "Harian", "GoPay", "EWALLET", 350_000),
		},
		Envelopes: []EnvelopeInput{
			limit("makan", "Makan", "NEEDS", 1_500_000),
			limit("transport", "Transport", "NEEDS", 600_000),
			limit("hiburan", "Hiburan", "WANTS", 400_000),
			limit("internet", "Internet", "NEEDS", 395_000),
			goal("darurat", "Dana Darurat", 6_000_000, date(12)),
			goal("bali", "Liburan Bali", 8_000_000, date(4)),
		},
		Allocations: []Allocation{
			{AccountRef: "harian", EnvelopeRef: "makan", AmountMinor: 800_000},
			{AccountRef: "harian", EnvelopeRef: "transport", AmountMinor: 380_000},
			{AccountRef: "tabungan", EnvelopeRef: "darurat", AmountMinor: 600_000},
			{AccountRef: "tabungan", EnvelopeRef: "bali", AmountMinor: 1_400_000},
			{AccountRef: "bca", EnvelopeRef: "hiburan", AmountMinor: 400_000},
			{AccountRef: "bca", EnvelopeRef: "internet", AmountMinor: 395_000},
		},
	}
}

// sampleAssets are two coins and two shares. The prices are made up: the app takes prices from the user.
func sampleAssets() []wealth.CreateInput {
	asset := func(class, name, symbol, quantity, avg, price, quote string) wealth.CreateInput {
		return wealth.CreateInput{
			Class: class, Name: name, Symbol: &symbol, Quantity: quantity, AvgBuyPrice: &avg, CurrentPrice: price, QuoteCurrency: quote,
		}
	}
	return []wealth.CreateInput{
		asset("CRYPTO", "Bitcoin", "BTC", "0.01", "1500000000", "1620000000", "IDR"),
		asset("CRYPTO", "Solana", "SOL", "2", "2600000", "2450000", "IDR"),
		asset("STOCK", "Bank Central Asia", "BBCA", "500", "9400", "9700", "IDR"),
		asset("STOCK", "Apple", "AAPL", "3", "215", "245.5", "USD"),
	}
}

// sampleJournals records the pay and four purchases of the mockups, dated back from now.
func sampleJournals(ctx context.Context, q *store.Queries, userID uuid.UUID, res Result, now time.Time) error {
	acc, env := map[string]uuid.UUID{}, map[string]uuid.UUID{}
	for _, r := range res.Accounts {
		acc[r.ClientRef] = r.ID
	}
	for _, r := range res.Envelopes {
		env[r.ClientRef] = r.ID
	}
	l := ledger.NewService(nil, time.Now)
	entry := func(typ, account, envelopeRef, note string, amount int64, at time.Time) error {
		in := ledger.EntryInput{AccountID: acc[account], AmountMinor: amount, OccurredAt: at, Note: &note}
		if envelopeRef != "" {
			e := env[envelopeRef]
			in.EnvelopeID = &e
		}
		if _, err := l.EntryTx(ctx, q, userID, typ, in, nil); err != nil {
			return fmt.Errorf("sample %s %q: %w", typ, note, err)
		}
		return nil
	}
	ago := func(days int) time.Time { return now.AddDate(0, 0, -days).Add(-time.Minute) }
	// The pay of the 1st, or a minute ago when the month has just begun.
	pay := time.Date(now.Year(), now.Month(), 1, 9, 0, 0, 0, now.Location())
	if pay.After(ago(0)) {
		pay = ago(0)
	}
	for _, j := range []struct {
		typ, account, envelope, note string
		amount                       int64
		at                           time.Time
	}{
		{"INCOME", "bca", "", "Gaji", 4_500_000, pay},
		{"EXPENSE", "harian", "makan", "Makan siang", 48_000, ago(1)},
		{"EXPENSE", "harian", "transport", "Bensin", 80_000, ago(3)},
		{"EXPENSE", "bca", "hiburan", "Nonton", 85_000, ago(2)},
		{"EXPENSE", "gopay", "", "Kopi", 25_000, ago(0)},
	} {
		if err := entry(j.typ, j.account, j.envelope, j.note, j.amount, j.at); err != nil {
			return err
		}
	}
	return nil
}
