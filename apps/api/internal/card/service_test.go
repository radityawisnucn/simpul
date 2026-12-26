package card_test

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func setup(t *testing.T) (*card.Service, *pgxpool.Pool) {
	t.Helper()
	pool := testdb.New(t)
	return card.NewService(pool, newCipher(t)), pool
}

func newUser(t *testing.T, pool *pgxpool.Pool, demo bool) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	var expires *time.Time
	if demo {
		at := time.Now().Add(time.Hour)
		expires = &at
	}
	err := pool.QueryRow(context.Background(), `INSERT INTO users
		(email, password_hash, display_name, is_demo, demo_expires_at, is_onboarded, income_frequency)
		VALUES ($1, 'x', 'User', $2, $3, true, 'DAILY') RETURNING id`,
		fmt.Sprintf("u%s@example.com", uuid.NewString()), demo, expires).Scan(&id)
	if err != nil {
		t.Fatalf("newUser: %v", err)
	}
	return id
}

func create(t *testing.T, s *card.Service, uid uuid.UUID, name, number string) card.Card {
	t.Helper()
	c, err := s.Create(context.Background(), uid, card.CreateInput{Name: name, Number: number})
	if err != nil {
		t.Fatalf("create %q: %v", name, err)
	}
	return c
}

func list(t *testing.T, s *card.Service, uid uuid.UUID) []card.Card {
	t.Helper()
	cs, err := s.List(context.Background(), uid)
	if err != nil {
		t.Fatal(err)
	}
	return cs
}

func names(cs []card.Card) []string {
	out := make([]string, len(cs))
	for i, c := range cs {
		out[i] = c.Name
	}
	return out
}

// TC-API-036 and FR-CRD-06: the stored bytes differ from the plaintext, the list still shows the last four.
func TestCreate_StoresEncryptedNumber(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)

	c := create(t, s, uid, "Alfamart", "ID-4006381333931")
	if c.Number != "ID-4006381333931" || c.Last4 != "3931" || c.Format != "QR" || c.Color != card.DefaultColor {
		t.Fatalf("created: %+v", c)
	}

	var enc []byte
	var last4 string
	if err := pool.QueryRow(context.Background(),
		`SELECT card_number_enc, card_number_last4 FROM member_cards WHERE id = $1`, c.ID).Scan(&enc, &last4); err != nil {
		t.Fatal(err)
	}
	if bytes.Contains(enc, []byte("4006381333931")) || last4 != "3931" {
		t.Fatalf("stored enc=%x last4=%q", enc, last4)
	}
	if got := list(t, s, uid); len(got) != 1 || got[0].Number != "ID-4006381333931" {
		t.Fatalf("list: %+v", got)
	}
}

func TestCreate_ShortNumberKeepsWholeAsLast4(t *testing.T) {
	s, pool := setup(t)
	if c := create(t, s, newUser(t, pool, false), "Kopi", "12"); c.Last4 != "12" {
		t.Fatalf("last4 = %q", c.Last4)
	}
}

func TestCreate_Validates(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	format := "EAN13"
	_, err := s.Create(context.Background(), uid, card.CreateInput{Name: "Toko", Number: "4006381333932", Format: &format})
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || ve.Fields[0].Field != "cardNumber" {
		t.Fatalf("err = %v", err)
	}
	if n := len(list(t, s, uid)); n != 0 {
		t.Fatalf("%d cards saved", n)
	}
}

func TestList_FavoritesFirstThenManualOrder(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	a, b, c := create(t, s, uid, "A", "1"), create(t, s, uid, "B", "2"), create(t, s, uid, "C", "3")
	if got := names(list(t, s, uid)); fmt.Sprint(got) != "[A B C]" {
		t.Fatalf("new cards go last: %v", got)
	}
	fav := true
	if _, err := s.Update(ctx, uid, c.ID, card.UpdateInput{IsFavorite: &fav}); err != nil {
		t.Fatal(err)
	}
	if got := names(list(t, s, uid)); fmt.Sprint(got) != "[C A B]" {
		t.Fatalf("favorite first: %v", got)
	}
	first := int32(-1)
	if _, err := s.Update(ctx, uid, b.ID, card.UpdateInput{SortOrder: &first}); err != nil {
		t.Fatal(err)
	}
	if got := names(list(t, s, uid)); fmt.Sprint(got) != "[C B A]" {
		t.Fatalf("sort order: %v", got)
	}
	_ = a
}

func TestUpdate_PatchesOnlySentFields(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	note := "member sejak 2020"
	c, err := s.Create(ctx, uid, card.CreateInput{Name: "Kopi", Number: "98765", Note: &note})
	if err != nil {
		t.Fatal(err)
	}
	var encBefore []byte
	_ = pool.QueryRow(ctx, `SELECT card_number_enc FROM member_cards WHERE id = $1`, c.ID).Scan(&encBefore)

	name := "Kopi Kenangan"
	u, err := s.Update(ctx, uid, c.ID, card.UpdateInput{Name: &name})
	if err != nil || u.Name != name || u.Number != "98765" || u.Note == nil || *u.Note != note {
		t.Fatalf("update: %+v, %v", u, err)
	}
	var encAfter []byte
	_ = pool.QueryRow(ctx, `SELECT card_number_enc FROM member_cards WHERE id = $1`, c.ID).Scan(&encAfter)
	if !bytes.Equal(encBefore, encAfter) {
		t.Fatal("number was re-encrypted by an update that did not send it")
	}

	empty := ""
	u, err = s.Update(ctx, uid, c.ID, card.UpdateInput{Note: &empty})
	if err != nil || u.Note != nil {
		t.Fatalf("clear note: %+v, %v", u, err)
	}

	number := "55555"
	u, err = s.Update(ctx, uid, c.ID, card.UpdateInput{Number: &number})
	if err != nil || u.Number != "55555" || u.Last4 != "5555" {
		t.Fatalf("new number: %+v, %v", u, err)
	}
	_ = pool.QueryRow(ctx, `SELECT card_number_enc FROM member_cards WHERE id = $1`, c.ID).Scan(&encAfter)
	if bytes.Equal(encBefore, encAfter) {
		t.Fatal("new number kept the old blob")
	}
}

// BR-40 holds on the merged state: a format change checks the stored number and the other way round.
func TestUpdate_ValidatesAgainstStoredPartner(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	c := create(t, s, uid, "Toko", "hello")

	ean := "EAN13"
	_, err := s.Update(ctx, uid, c.ID, card.UpdateInput{Format: &ean})
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || ve.Fields[0].Field != "cardNumber" {
		t.Fatalf("format-only: %v", err)
	}
	number := "4006381333931"
	if _, err := s.Update(ctx, uid, c.ID, card.UpdateInput{Format: &ean, Number: &number}); err != nil {
		t.Fatalf("both: %v", err)
	}
	bad := "abc"
	if _, err := s.Update(ctx, uid, c.ID, card.UpdateInput{Number: &bad}); !errors.As(err, &ve) {
		t.Fatalf("number-only against EAN13: %v", err)
	}
	if got := list(t, s, uid)[0]; got.Number != number || got.Format != "EAN13" {
		t.Fatalf("failed updates changed the card: %+v", got)
	}
}

func TestOtherUsersCardIs404(t *testing.T) {
	s, pool := setup(t)
	ctx := context.Background()
	owner, other := newUser(t, pool, false), newUser(t, pool, false)
	c := create(t, s, owner, "Kopi", "123")

	name := "x"
	if _, err := s.Update(ctx, other, c.ID, card.UpdateInput{Name: &name}); !errors.Is(err, card.ErrNotFound) {
		t.Fatalf("update: %v", err)
	}
	if err := s.Delete(ctx, other, c.ID); !errors.Is(err, card.ErrNotFound) {
		t.Fatalf("delete: %v", err)
	}
	if n := len(list(t, s, other)); n != 0 {
		t.Fatalf("other user sees %d cards", n)
	}
	if got := list(t, s, owner); len(got) != 1 || got[0].Name != "Kopi" {
		t.Fatalf("owner's card changed: %+v", got)
	}
}

func TestDelete_IsSoftAndFreesALimitSlot(t *testing.T) {
	s, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, true)
	var first card.Card
	for i := range card.LimitDemo {
		c := create(t, s, uid, fmt.Sprintf("c%d", i), "1")
		if i == 0 {
			first = c
		}
	}
	if _, err := s.Create(ctx, uid, card.CreateInput{Name: "extra", Number: "1"}); !errors.Is(err, card.ErrLimitReached) {
		t.Fatalf("demo limit: %v", err)
	}
	if err := s.Delete(ctx, uid, first.ID); err != nil {
		t.Fatal(err)
	}
	var deletedAt *time.Time
	if err := pool.QueryRow(ctx, `SELECT deleted_at FROM member_cards WHERE id = $1`, first.ID).Scan(&deletedAt); err != nil || deletedAt == nil {
		t.Fatalf("row must stay with deleted_at set: %v %v", deletedAt, err)
	}
	if err := s.Delete(ctx, uid, first.ID); !errors.Is(err, card.ErrNotFound) {
		t.Fatalf("second delete: %v", err)
	}
	name := "x"
	if _, err := s.Update(ctx, uid, first.ID, card.UpdateInput{Name: &name}); !errors.Is(err, card.ErrNotFound) {
		t.Fatalf("update after delete: %v", err)
	}
	create(t, s, uid, "again", "1")
	if n := len(list(t, s, uid)); n != card.LimitDemo {
		t.Fatalf("%d active cards", n)
	}
}

func TestCreate_LimitForRegularUser(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	for i := range card.LimitUser {
		create(t, s, uid, fmt.Sprintf("c%d", i), "1")
	}
	if _, err := s.Create(context.Background(), uid, card.CreateInput{Name: "extra", Number: "1"}); !errors.Is(err, card.ErrLimitReached) {
		t.Fatalf("limit: %v", err)
	}
	// Another user is not affected.
	create(t, s, newUser(t, pool, false), "mine", "1")
}

func TestCreate_ConcurrentCreatesRespectTheLimit(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	for i := range card.LimitUser - 10 {
		create(t, s, uid, fmt.Sprintf("c%d", i), "1")
	}
	var wg sync.WaitGroup
	var mu sync.Mutex
	ok, limited := 0, 0
	for i := range 20 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, err := s.Create(context.Background(), uid, card.CreateInput{Name: fmt.Sprintf("race%d", i), Number: "1"})
			mu.Lock()
			defer mu.Unlock()
			switch {
			case err == nil:
				ok++
			case errors.Is(err, card.ErrLimitReached):
				limited++
			default:
				t.Errorf("create: %v", err)
			}
		}()
	}
	wg.Wait()
	if ok != 10 || limited != 10 || len(list(t, s, uid)) != card.LimitUser {
		t.Fatalf("ok=%d limited=%d total=%d", ok, limited, len(list(t, s, uid)))
	}
}

// The row identity is authenticated: a blob copied to another row or user does not open.
func TestList_RefusesASwappedBlob(t *testing.T) {
	s, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false)
	a, b := create(t, s, uid, "A", "1111"), create(t, s, uid, "B", "2222")
	if _, err := pool.Exec(ctx, `UPDATE member_cards SET card_number_enc =
		(SELECT card_number_enc FROM member_cards WHERE id = $1) WHERE id = $2`, a.ID, b.ID); err != nil {
		t.Fatal(err)
	}
	if _, err := s.List(ctx, uid); !errors.Is(err, card.ErrDecrypt) {
		t.Fatalf("err = %v, want ErrDecrypt", err)
	}
}

// ADR-0045.
func TestCategory(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	c := create(t, s, uid, "Gym", "123")
	if c.Category != card.DefaultCategory {
		t.Fatalf("not given: %q", c.Category)
	}
	sport, name, wrong := "SPORT", "Gym 2", "GOLF"
	c, err := s.Update(ctx, uid, c.ID, card.UpdateInput{Category: &sport})
	if err != nil || c.Category != sport {
		t.Fatalf("changed: %+v, %v", c, err)
	}
	if c, err = s.Update(ctx, uid, c.ID, card.UpdateInput{Name: &name}); err != nil || c.Category != sport {
		t.Fatalf("a rename keeps it: %+v, %v", c, err)
	}
	if got := list(t, s, uid); got[0].Category != sport {
		t.Errorf("listed: %q", got[0].Category)
	}
	var ve *auth.ValidationError
	if _, err = s.Create(ctx, uid, card.CreateInput{Name: "x", Number: "1", Category: &wrong}); !errors.As(err, &ve) || ve.Fields[0].Field != "category" {
		t.Errorf("unknown category: %v", err)
	}
}
