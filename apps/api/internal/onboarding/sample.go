package onboarding

import (
	"context"
	"errors"
	"fmt"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

// ErrNotDemo is a registered user asking for the sample data, which only a demo user gets (FR-ONB-14).
var ErrNotDemo = errors.New("sample data is for demo users")

// Sample sets up a demo user with the sample data and marks them onboarded (FR-ONB-14, ADR-0038): the same
// setup as Complete, then months of journals through the ledger, bills, investments and member cards, in the
// transaction idempotency.Run opens, so a failure leaves nothing behind and a retry with the same key answers
// the stored result.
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
		return s.seed(ctx, q, user)
	})
	if err != nil {
		return Result{}, fmt.Errorf("onboarding: sample: %w", err)
	}
	return out, nil
}

// SampleSpace gives the login of userID a Space filled with the sample, or answers the one it has (ADR-0061).
func (s *Service) SampleSpace(ctx context.Context, userID uuid.UUID, key idempotency.Key) (auth.Space, error) {
	if key.ID == uuid.Nil {
		return auth.Space{}, ErrKeyRequired
	}
	out, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (auth.Space, error) {
		sp, made, err := auth.CreateSampleSpaceTx(ctx, q, userID)
		if err != nil || !made {
			return sp, err
		}
		user, err := q.GetUserByID(ctx, sp.ID)
		if err != nil {
			return auth.Space{}, fmt.Errorf("get space: %w", err)
		}
		if _, err := s.seed(ctx, q, user); err != nil {
			return auth.Space{}, err
		}
		sp.IsOnboarded = true
		return sp, nil
	})
	if err != nil {
		return auth.Space{}, fmt.Errorf("onboarding: sample space: %w", err)
	}
	return out, nil
}

// seed is the sample itself, for a user who has not been set up.
func (s *Service) seed(ctx context.Context, q *store.Queries, user store.User) (Result, error) {
	userID := user.ID
	cats, err := sampleCategories(ctx, q)
	if err != nil {
		return Result{}, err
	}
	loc, err := time.LoadLocation(user.Timezone)
	if err != nil {
		loc = time.UTC
	}
	now := time.Now().In(loc)
	p, err := validate(sampleInput(user, cats, now))
	if err != nil {
		return Result{}, err
	}
	res, err := complete(ctx, q, userID, p)
	if err != nil {
		return Result{}, err
	}
	w := sampleWriter{q: q, userID: userID, cats: cats, accounts: refs(res.Accounts), envelopes: refs(res.Envelopes), ledger: ledger.NewService(nil, time.Now), bills: map[string]*sampleBill{}}
	if err := w.createBills(ctx, now); err != nil {
		return Result{}, err
	}
	for _, e := range sampleEvents(now) {
		if err := w.write(ctx, e); err != nil {
			return Result{}, fmt.Errorf("sample %s %q: %w", e.kind, e.note, err)
		}
	}
	if err := w.settleBills(ctx); err != nil {
		return Result{}, err
	}
	for _, a := range sampleAssets(now) {
		if _, err := wealth.CreateTx(ctx, q, userID, a); err != nil {
			return Result{}, fmt.Errorf("sample asset %q: %w", a.Name, err)
		}
	}
	if s.cards != nil {
		for _, c := range sampleCards() {
			if _, err := s.cards.CreateTx(ctx, q, userID, c); err != nil {
				return Result{}, fmt.Errorf("sample card %q: %w", c.Name, err)
			}
		}
	}
	return res, nil
}

func ptr[T any](v T) *T { return &v }

func refs(rs []Ref) map[string]uuid.UUID {
	out := make(map[string]uuid.UUID, len(rs))
	for _, r := range rs {
		out[r.ClientRef] = r.ID
	}
	return out
}

func sampleCategories(ctx context.Context, q *store.Queries) (map[string]uuid.UUID, error) {
	rows, err := q.ListCategories(ctx)
	if err != nil {
		return nil, fmt.Errorf("list categories: %w", err)
	}
	out := make(map[string]uuid.UUID, len(rows))
	for _, r := range rows {
		out[r.Code] = r.ID
	}
	return out, nil
}

// sampleBudget is a monthly Budget, topped up to its limit on the 1st from the Free Funds of one account.
type sampleBudget struct {
	ref, name, kind, icon, category, account string
	limit                                    int64
}

var sampleBudgets = []sampleBudget{
	{"makan", "Makan", "NEEDS", "restaurant", "food_drinks", "harian", 900_000},
	{"dapur", "Belanja dapur", "NEEDS", "shopping_basket", "groceries", "harian", 800_000},
	{"transport", "Transport", "NEEDS", "directions_car", "transport", "harian", 300_000},
	{"kos", "Kos", "NEEDS", "home", "housing", "bca", 1_200_000},
	{"tagihan", "Tagihan", "NEEDS", "receipt_long", "bills_utilities", "bca", 950_000},
	{"sehat", "Kesehatan", "NEEDS", "favorite", "health", "bca", 250_000},
	{"hiburan", "Hiburan", "WANTS", "smart_display", "entertainment", "bca", 300_000},
	{"ngopi", "Ngopi", "WANTS", "local_cafe", "food_drinks", "gopay", 200_000},
}

// sampleGoal gets the same amount every month from the Pocket "Tabungan".
type sampleGoal struct {
	ref, name       string
	target, monthly int64
	months          int // until it is due
	parts           []envelope.GoalPart
}

var sampleGoals = []sampleGoal{
	{"darurat", "Dana Darurat", 12_000_000, 700_000, 12, nil},
	{"bali", "Liburan Bali", 8_000_000, 900_000, 4, []envelope.GoalPart{
		{Name: "Tiket berangkat", AmountMinor: 1_400_000, Paid: true}, {Name: "Tiket pulang", AmountMinor: 1_400_000},
		{Name: "Penginapan", AmountMinor: 3_000_000}, {Name: "Jajan", AmountMinor: 1_500_000},
	}},
	{"laptop", "Laptop baru", 14_000_000, 500_000, 9, nil},
}

// sampleInput is the setup: Jago with two Pockets, BCA, GoPay, cash and a dollar Wallet that only tracks, all
// still empty. Names are Indonesian
// whatever the locale, as the mockups are. The profile keeps the user's locale and time zone; the income
// period starts on the 1st of this month.
func sampleInput(u store.User, cats map[string]uuid.UUID, now time.Time) Input {
	bank := func(ref, code, name, institution, typ string) AccountInput {
		return AccountInput{ClientRef: ref, Account: account.CreateInput{
			Name: name, Type: typ, InstitutionCode: &code, InstitutionName: institution, Currency: "IDR", IsBudgeted: ptr(true),
		}}
	}
	pocket := func(ref, name string) AccountInput {
		return AccountInput{ClientRef: ref, ParentRef: ptr("jago"), Account: account.CreateInput{Name: name}}
	}
	in := Input{
		Profile: Profile{
			Locale: u.Locale, BaseCurrency: "IDR", Timezone: &u.Timezone, IncomeFrequency: "MONTHLY",
			IncomeAnchor: ptr(time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, time.UTC)),
		},
		Accounts: []AccountInput{
			bank("jago", "jago", "Utama", "Jago", "BANK"), pocket("harian", "Harian"), pocket("tabungan", "Tabungan"),
			bank("bca", "bca", "Gaji", "BCA", "BANK"),
			bank("gopay", "gopay", "Harian", "GoPay", "EWALLET"),
			bank("tunai", "cash", "Dompet", "Tunai", "CASH"),
			{ClientRef: "dolar", Account: account.CreateInput{
				Name: "Dolar", Type: "BANK", InstitutionName: "Wise", Currency: "USD", IsBudgeted: ptr(false),
			}},
		},
	}
	for _, b := range sampleBudgets {
		in.Envelopes = append(in.Envelopes, EnvelopeInput{ClientRef: b.ref, Envelope: envelope.CreateInput{
			Name: b.name, Kind: b.kind, Icon: ptr(b.icon), Period: "MONTHLY", LimitMinor: ptr(b.limit), DefaultCategoryID: ptr(cats[b.category]),
		}})
	}
	for _, g := range sampleGoals {
		in.Envelopes = append(in.Envelopes, EnvelopeInput{ClientRef: g.ref, Envelope: envelope.CreateInput{
			Name: g.name, Kind: "SAVINGS", TargetMinor: ptr(g.target), TargetParts: g.parts, TargetDate: ptr(time.Date(now.Year(), now.Month()+time.Month(g.months), 1, 0, 0, 0, 0, time.UTC)),
		}})
	}
	return in
}

// sampleAssets covers every class. The prices are made up: the app takes prices from the user.
func sampleAssets(now time.Time) []wealth.CreateInput {
	asset := func(class, name, symbol, quantity, avg, price, quote string) wealth.CreateInput {
		return wealth.CreateInput{
			Class: class, Name: name, Symbol: &symbol, Quantity: quantity, AvgBuyPrice: &avg, CurrentPrice: price, QuoteCurrency: quote,
		}
	}
	dated := func(class, name, price, interest string, months int) wealth.CreateInput {
		due := time.Date(now.Year(), now.Month()+time.Month(months), 15, 0, 0, 0, 0, time.UTC)
		return wealth.CreateInput{Class: class, Name: name, CurrentPrice: price, QuoteCurrency: "IDR", InterestRatePct: &interest, MaturityDate: &due}
	}
	return []wealth.CreateInput{
		asset("STOCK", "Bank Central Asia", "BBCA", "500", "9400", "9700", "IDR"),
		asset("STOCK", "Telkom Indonesia", "TLKM", "1000", "3100", "2950", "IDR"),
		asset("STOCK", "Apple", "AAPL", "3", "215", "245.5", "USD"),
		asset("CRYPTO", "Bitcoin", "BTC", "0.01", "1500000000", "1620000000", "IDR"),
		asset("CRYPTO", "Solana", "SOL", "2", "2600000", "2450000", "IDR"),
		asset("MUTUAL_FUND", "Reksa Dana Pasar Uang", "RDPU", "2500", "1450", "1512", "IDR"),
		asset("GOLD", "Emas batangan", "XAU", "5", "1350000", "1480000", "IDR"),
		dated("DEPOSIT", "Deposito BCA", "10000000", "4.25", 5),
		dated("DEBT", "Cicilan motor", "6400000", "9.5", 10),
	}
}

func sampleCards() []card.CreateInput {
	c := func(name, note, category, format, number, color string) card.CreateInput {
		return card.CreateInput{Name: name, Note: &note, Category: &category, Format: &format, Number: number, Color: &color}
	}
	return []card.CreateInput{ // the cards of mockup S60; the numbers are made up
		c("Alfamart", "Member", "SHOPPING", card.FormatEAN13, "8990000000013", "#4A20D8"),
		c("Indomaret", "Poinku", "SHOPPING", card.FormatCode128, "880122761093", "#7A3E9D"),
		c("Toko Buku", "Anggota", "SHOPPING", card.FormatCode39, "BUKU-7750", "#6550AC"),
		c("Gym", "Bulanan", "SPORT", card.FormatCode128, "GYM-CONTOH-0264", "#475569"),
		c("Kopi Tetangga", "Kartu stempel", "FOOD", card.FormatQR, "KT-2209-3318", "#0A0B12"),
	}
}

// sampleEvent is one journal. Accounts, Budgets and categories go by their ref or code.
type sampleEvent struct {
	at       time.Time
	kind     string // OPENING, INCOME, EXPENSE, TRANSFER or ALLOCATION
	account  string
	to       string // TRANSFER only
	envelope string // empty is Free Funds
	category string
	note     string
	amount   int64
	lines    []sampleLine // ALLOCATION only
}

type sampleLine struct {
	envelope string
	amount   int64
}

// spend is a purchase of every month; notes and, unless fixed, the amount change from month to month.
type spend struct {
	day, hour, minute           int
	account, envelope, category string
	amount                      int64
	fixed                       bool
	notes                       []string
}

var sampleSpends = []spend{
	{1, 10, 0, "bca", "kos", "housing", 1_200_000, true, []string{"Kos bulanan"}},
	{1, 19, 10, "harian", "makan", "food_drinks", 32_000, false, []string{"Pecel lele", "Nasi goreng", "Sate ayam"}},
	{2, 12, 20, "harian", "makan", "food_drinks", 28_000, false, []string{"Makan siang", "Nasi padang"}},
	{2, 17, 40, "harian", "dapur", "groceries", 165_000, false, []string{"Belanja mingguan"}},
	{3, 8, 10, "gopay", "ngopi", "food_drinks", 24_000, false, []string{"Kopi susu", "Es kopi"}},
	{3, 18, 0, "harian", "transport", "transport", 60_000, false, []string{"Bensin"}},
	{4, 12, 15, "harian", "makan", "food_drinks", 25_000, false, []string{"Ayam geprek", "Mie ayam", "Gado-gado"}},
	{5, 9, 0, "bca", "tagihan", "bills_utilities", 395_000, true, []string{"Internet"}},
	{6, 19, 30, "bca", "hiburan", "entertainment", 85_000, false, []string{"Nonton", "Boling", "Konser kecil"}},
	{7, 12, 30, "harian", "makan", "food_drinks", 96_000, false, []string{"Makan bareng teman", "Makan keluarga"}},
	{8, 8, 15, "gopay", "ngopi", "food_drinks", 27_000, false, []string{"Cappuccino", "Matcha latte"}},
	{9, 17, 30, "harian", "dapur", "groceries", 148_000, false, []string{"Belanja mingguan"}},
	{10, 10, 0, "bca", "tagihan", "subscriptions", 54_990, true, []string{"Langganan musik"}},
	{10, 10, 30, "dolar", "", "subscriptions", 1_100, true, []string{"Penyimpanan awan"}},
	{10, 12, 30, "harian", "makan", "food_drinks", 35_000, false, []string{"Soto betawi", "Rawon", "Ketoprak"}},
	{11, 18, 20, "harian", "transport", "transport", 22_000, false, []string{"Ojek online"}},
	{12, 19, 0, "harian", "makan", "food_drinks", 45_000, false, []string{"Martabak", "Pizza", "Roti bakar"}},
	{13, 9, 30, "tunai", "", "transport", 5_000, true, []string{"Parkir"}},
	{14, 8, 5, "gopay", "ngopi", "food_drinks", 29_000, false, []string{"Americano", "Kopi susu"}},
	{15, 10, 0, "bca", "tagihan", "bills_utilities", 100_000, true, []string{"Pulsa dan paket data"}},
	{15, 13, 0, "harian", "makan", "food_drinks", 31_000, false, []string{"Makan siang", "Bakmi"}},
	{16, 17, 30, "harian", "dapur", "groceries", 172_000, false, []string{"Belanja mingguan"}},
	{17, 18, 0, "harian", "transport", "transport", 60_000, false, []string{"Bensin"}},
	{18, 19, 45, "harian", "makan", "food_drinks", 128_000, false, []string{"Sushi", "Steak", "Korean BBQ"}},
	{19, 11, 0, "bca", "sehat", "health", 145_000, false, []string{"Vitamin", "Periksa gigi", "Obat flu"}},
	{20, 8, 20, "gopay", "ngopi", "food_drinks", 26_000, false, []string{"Kopi susu", "Es leci"}},
	{20, 9, 0, "bca", "tagihan", "bills_utilities", 300_000, false, []string{"Token listrik"}},
	{21, 16, 0, "bca", "", "shopping", 215_000, false, []string{"Kaos", "Sepatu", "Lampu meja", "Tas"}},
	{22, 12, 20, "harian", "makan", "food_drinks", 27_000, false, []string{"Makan siang", "Nasi uduk"}},
	{23, 17, 40, "harian", "dapur", "groceries", 139_000, false, []string{"Belanja mingguan"}},
	{23, 20, 0, "bca", "hiburan", "entertainment", 120_000, false, []string{"Gim", "Karaoke", "Museum"}},
	{24, 12, 10, "harian", "makan", "food_drinks", 33_000, false, []string{"Nasi campur", "Ramen"}},
	{25, 8, 10, "gopay", "ngopi", "food_drinks", 25_000, false, []string{"Es kopi", "Kopi tubruk"}},
	{26, 9, 10, "harian", "transport", "transport", 34_000, false, []string{"Kereta", "Taksi online"}},
	{26, 19, 30, "harian", "makan", "food_drinks", 30_000, false, []string{"Bakso", "Seblak"}},
	{27, 10, 0, "tunai", "", "family_gifts", 100_000, false, []string{"Kado ulang tahun", "Sumbangan", "Oleh-oleh"}},
	{28, 12, 0, "harian", "makan", "food_drinks", 29_000, false, []string{"Makan siang", "Bubur ayam"}},
	{28, 17, 45, "harian", "dapur", "groceries", 95_000, false, []string{"Buah dan sayur"}},
}

const (
	sampleMonths  = 5 // this month and the four before it
	samplePay     = "Gaji"
	samplePayHour = 9
	sampleStreak  = 14 // the last days in a row with something recorded, today included
)

// sampleEvents is every journal of the sample in order of time, none after now, whose location is the
// user's. It depends on nothing but now.
func sampleEvents(now time.Time) []sampleEvent {
	var out []sampleEvent
	cells := map[string]int64{} // what each Budget holds
	add := func(e sampleEvent) bool {
		if e.at.After(now) {
			return false
		}
		if e.kind == "EXPENSE" {
			cells[e.envelope] -= e.amount
		}
		out = append(out, e)
		return true
	}
	for m := range sampleMonths {
		at := func(day, hour, minute int) time.Time {
			return time.Date(now.Year(), now.Month()-time.Month(sampleMonths-1-m), day, hour, minute, 0, 0, now.Location())
		}
		// Every amount differs by up to a tenth between months, in steps of Rp 500.
		vary := func(amount int64, seed int) int64 { return amount * int64(90+(m*7+seed*3)%21) / 100 / 500 * 500 }

		var month []sampleEvent
		if m == 0 {
			for i, o := range []sampleLine{{"harian", 650_000}, {"tabungan", 2_400_000}, {"bca", 3_200_000}, {"gopay", 180_000}, {"tunai", 150_000}, {"dolar", 42_000}} {
				month = append(month, sampleEvent{at: at(1, 8, i), kind: "OPENING", account: o.envelope, amount: o.amount})
			}
		}
		month = append(month, sampleEvent{at: at(1, samplePayHour, 0), kind: "INCOME", account: "bca", category: "salary", note: samplePay, amount: 8_000_000})
		for i, t := range []struct {
			to, note string
			amount   int64
		}{{"harian", "Jatah harian", 2_000_000}, {"tabungan", "Tabungan bulanan", 2_100_000}, {"gopay", "Isi GoPay", 300_000}, {"tunai", "Tarik tunai", 200_000}} {
			month = append(month, sampleEvent{at: at(1, 9, 10+i), kind: "TRANSFER", account: "bca", to: t.to, note: t.note, amount: t.amount})
		}
		for _, s := range sampleSpends {
			amount := s.amount
			if !s.fixed {
				amount = vary(amount, s.day)
			}
			month = append(month, sampleEvent{
				at: at(s.day, s.hour, s.minute), kind: "EXPENSE", account: s.account, envelope: s.envelope, category: s.category,
				note: s.notes[m%len(s.notes)], amount: amount,
			})
		}
		if m%2 == 0 {
			month = append(month, sampleEvent{at: at(12, 15, 0), kind: "INCOME", account: "bca", category: "freelance", note: "Proyek lepas", amount: vary(1_250_000, m)})
		}
		month = append(month, sampleEvent{at: at(28, 9, 0), kind: "INCOME", account: "tabungan", category: "interest", note: "Bunga tabungan", amount: vary(18_500, m)})

		slices.SortStableFunc(month, func(a, b sampleEvent) int { return a.at.Compare(b.at) })
		// Between the transfers and the first purchase. The cells are known here: last month is done.
		filled := false
		for _, e := range month {
			if !filled && e.kind == "EXPENSE" {
				filled = true
				for i, account := range []string{"harian", "bca", "gopay", "tabungan"} {
					lines := sampleTopUp(account, cells)
					if add(sampleEvent{at: at(1, 9, 30+i), kind: "ALLOCATION", account: account, lines: lines}) {
						for _, l := range lines {
							cells[l.envelope] += l.amount
						}
					}
				}
			}
			add(e)
		}
	}
	return sampleFillDays(out, now)
}

// sampleTopUp fills the Budgets kept in account up to their limit, and puts the monthly amount in each goal.
func sampleTopUp(account string, cells map[string]int64) []sampleLine {
	var lines []sampleLine
	for _, b := range sampleBudgets {
		if missing := b.limit - cells[b.ref]; b.account == account && missing > 0 {
			lines = append(lines, sampleLine{b.ref, missing})
		}
	}
	if account == "tabungan" {
		for _, g := range sampleGoals {
			lines = append(lines, sampleLine{g.ref, g.monthly})
		}
	}
	return lines
}

// sampleFillDays adds a snack to each of the last days that has nothing recorded, so the streak runs to today.
func sampleFillDays(events []sampleEvent, now time.Time) []sampleEvent {
	day := func(t time.Time) string { return t.Format(time.DateOnly) }
	seen := map[string]bool{}
	for _, e := range events {
		if e.kind == "INCOME" || e.kind == "EXPENSE" || e.kind == "TRANSFER" {
			seen[day(e.at)] = true
		}
	}
	for back := range sampleStreak {
		at := time.Date(now.Year(), now.Month(), now.Day()-back, 16, 0, 0, 0, now.Location())
		if at.After(now) {
			at = now.Add(-time.Minute)
		}
		if !seen[day(at)] {
			seen[day(at)] = true
			events = append(events, sampleEvent{at: at, kind: "EXPENSE", account: "tunai", category: "food_drinks", note: "Jajan", amount: 10_000})
		}
	}
	slices.SortStableFunc(events, func(a, b sampleEvent) int { return a.at.Compare(b.at) })
	return events
}

// sampleWriter turns events into journals inside the caller's transaction, which holds the user lock.
type sampleWriter struct {
	q                         *store.Queries
	userID                    uuid.UUID
	accounts, envelopes, cats map[string]uuid.UUID
	ledger                    *ledger.Service
	bills                     map[string]*sampleBill // by name, which is the note of each payment
}

type sampleBill struct {
	item     recurring.Item
	lastPaid *time.Time
}

func (w sampleWriter) write(ctx context.Context, e sampleEvent) error {
	var note *string
	if e.note != "" {
		note = &e.note
	}
	switch e.kind {
	case "TRANSFER":
		_, err := w.ledger.AccountTransferTx(ctx, w.q, w.userID, ledger.AccountTransferInput{
			FromAccountID: w.accounts[e.account], ToAccountID: w.accounts[e.to], AmountMinor: e.amount, OccurredAt: e.at, Note: note, EnteredAt: &e.at,
		})
		return err
	case "OPENING", "ALLOCATION":
		rows, err := w.q.LockAccountsByID(ctx, store.LockAccountsByIDParams{UserID: w.userID, Ids: []uuid.UUID{w.accounts[e.account]}})
		if err != nil {
			return fmt.Errorf("lock account: %w", err)
		}
		if len(rows) != 1 {
			return fmt.Errorf("account %q not found", e.account)
		}
		if e.kind == "OPENING" {
			_, err = ledger.OpenBalance(ctx, w.q, w.userID, true, rows[0], e.amount, e.at)
			return err
		}
		lines := make([]ledger.AllocationLine, len(e.lines))
		for i, l := range e.lines {
			lines[i] = ledger.AllocationLine{EnvelopeID: w.envelopes[l.envelope], AmountMinor: l.amount}
		}
		_, err = ledger.Allocate(ctx, w.q, w.userID, true, rows[0], lines, e.at)
		return err
	default:
		in := ledger.EntryInput{
			AccountID: w.accounts[e.account], AmountMinor: e.amount, OccurredAt: e.at, Note: note, CategoryID: ptr(w.cats[e.category]), EnteredAt: &e.at,
		}
		if e.envelope != "" {
			in.EnvelopeID = ptr(w.envelopes[e.envelope])
		}
		if b := w.bills[e.note]; b != nil {
			in.RecurringItemID, b.lastPaid = &b.item.ID, &e.at
		}
		_, err := w.ledger.EntryTx(ctx, w.q, w.userID, e.kind, in, nil)
		return err
	}
}

// createBills makes the fixed costs of the plan bills, each next due after the last one the plan pays.
func (w sampleWriter) createBills(ctx context.Context, now time.Time) error {
	for _, s := range sampleSpends {
		if s.envelope != "tagihan" && s.envelope != "kos" {
			continue
		}
		from := now
		if now.Day() == s.day && !time.Date(now.Year(), now.Month(), s.day, s.hour, s.minute, 0, 0, now.Location()).After(now) {
			from = now.AddDate(0, 0, 1)
		}
		item, err := recurring.CreateMonthlyBillTx(ctx, w.q, w.userID, recurring.CreateInput{
			Name: s.notes[0], AmountMinor: s.amount, AccountID: w.accounts[s.account],
			EnvelopeID: ptr(w.envelopes[s.envelope]), CategoryID: ptr(w.cats[s.category]),
		}, s.day, from)
		if err != nil {
			return fmt.Errorf("sample bill %q: %w", s.notes[0], err)
		}
		w.bills[item.Name] = &sampleBill{item: item}
	}
	month := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, time.UTC)
	payday := now
	if now.Day() == 1 && now.Hour() >= samplePayHour {
		payday = now.AddDate(0, 0, 1)
	}
	for _, r := range []struct {
		from time.Time
		in   recurring.CreateInput
	}{
		{payday, recurring.CreateInput{Kind: "INCOME", Name: samplePay, AmountMinor: 8_000_000, CategoryID: ptr(w.cats["salary"]), Cycle: recurring.Monthly, AnchorDate: month}},
		{now, recurring.CreateInput{
			Kind: "EXPENSE", Name: "Pajak motor", AmountMinor: 285_000, EnvelopeID: ptr(w.envelopes["transport"]),
			CategoryID: ptr(w.cats["transport"]), Cycle: recurring.Yearly, AnchorDate: month.AddDate(0, 3, 14),
		}},
	} {
		r.in.AccountID = w.accounts["bca"]
		item, err := recurring.CreateTx(ctx, w.q, w.userID, r.in, r.from)
		if err != nil {
			return fmt.Errorf("sample bill %q: %w", r.in.Name, err)
		}
		w.bills[item.Name] = &sampleBill{item: item}
	}
	return nil
}

// settleBills notes when each bill was last paid, which is what "paid this month" reads.
func (w sampleWriter) settleBills(ctx context.Context) error {
	for name, b := range w.bills {
		if b.lastPaid == nil {
			continue
		}
		if _, err := w.q.AdvanceRecurringItem(ctx, store.AdvanceRecurringItemParams{
			UserID: w.userID, ID: b.item.ID, NextDueDate: pgtype.Date{Time: b.item.NextDueDate, Valid: true}, LastSettledAt: b.lastPaid,
		}); err != nil {
			return fmt.Errorf("sample bill %q: settle: %w", name, err)
		}
	}
	return nil
}
