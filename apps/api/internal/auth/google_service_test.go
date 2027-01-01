package auth_test

import (
	"context"
	"errors"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// fakeVerifier treats the ID token as a key into its identities.
type fakeVerifier map[string]auth.GoogleIdentity

func (f fakeVerifier) Verify(_ context.Context, tok string) (auth.GoogleIdentity, error) {
	id, ok := f[tok]
	if !ok {
		return auth.GoogleIdentity{}, auth.ErrInvalidCredentials
	}
	return id, nil
}

func (f *fixture) withGoogle(ids fakeVerifier) { f.svc.WithGoogle(ids) }

func TestGoogle_NewUserCreated(t *testing.T) {
	f := newFixture(t)
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "new@mail.com", Name: "  Rani Putri  "}})
	s, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientAndroid, "ua")
	if err != nil {
		t.Fatal(err)
	}
	if !s.User.HasGoogle || s.User.HasPassword || s.User.DisplayName != "Rani Putri" ||
		s.User.Email == nil || *s.User.Email != "new@mail.com" {
		t.Fatalf("profile: %+v", s.User)
	}
	if id, err := f.tokens.ParseAccess(s.AccessToken); err != nil || id != s.User.ID {
		t.Fatalf("access: %v %v", id, err)
	}
	again, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, "")
	if err != nil || again.User.ID != s.User.ID {
		t.Fatalf("second sign-in: id=%v err=%v", again.User.ID, err)
	}
}

func TestGoogle_DisplayNameFallbackAndTrim(t *testing.T) {
	f := newFixture(t)
	long := strings.Repeat("é", 70)
	f.withGoogle(fakeVerifier{
		"blank": {Sub: "sub-1", Email: "rani.p@mail.com", Name: "   "},
		"long":  {Sub: "sub-2", Email: "long@mail.com", Name: long},
	})
	s, err := f.svc.GoogleSignIn(context.Background(), "blank", "", auth.ClientWeb, "")
	if err != nil || s.User.DisplayName != "rani.p" {
		t.Fatalf("blank name: %q %v", s.User.DisplayName, err)
	}
	s, err = f.svc.GoogleSignIn(context.Background(), "long", "", auth.ClientWeb, "")
	if err != nil || s.User.DisplayName != strings.Repeat("é", 60) {
		t.Fatalf("long name: %q %v", s.User.DisplayName, err)
	}
}

// TC-API-004
func TestGoogle_LinksExistingEmailUser(t *testing.T) {
	f := newFixture(t)
	reg := f.register(t, "user@mail.com", auth.ClientWeb)
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "user@mail.com", Name: "Other"}})
	s, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, "")
	if err != nil {
		t.Fatal(err)
	}
	if s.User.ID != reg.User.ID || !s.User.HasGoogle || s.User.HasPassword || s.User.DisplayName != "Rani" {
		t.Fatalf("profile: %+v", s.User)
	}
	var sub string
	if err := f.pool.QueryRow(context.Background(), `SELECT google_sub FROM users WHERE id = $1`, reg.User.ID).Scan(&sub); err != nil || sub != "sub-1" {
		t.Fatalf("google_sub=%q err=%v", sub, err)
	}
}

// Pre-account-takeover guard: linking drops the unverified password and its sessions.
func TestGoogle_LinkClearsPasswordAndSessions(t *testing.T) {
	ctx := context.Background()
	f := newFixture(t)
	reg := f.register(t, "user@mail.com", auth.ClientWeb)
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "user@mail.com"}})
	s, err := f.svc.GoogleSignIn(ctx, "tok", "", auth.ClientWeb, "")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Login(ctx, auth.LoginInput{Email: "user@mail.com", Password: goodPassword, Client: auth.ClientWeb}); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("login with old password: err = %v, want ErrInvalidCredentials", err)
	}
	if _, err := f.svc.Refresh(ctx, reg.RefreshToken, auth.ClientWeb, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("refresh issued before link: err = %v, want ErrUnauthenticated", err)
	}
	if _, err := f.svc.Refresh(ctx, s.RefreshToken, auth.ClientWeb, ""); err != nil {
		t.Fatalf("google session refresh: %v", err)
	}
	// A second sign-in by sub leaves the Google session alone.
	s2, err := f.svc.GoogleSignIn(ctx, "tok", "", auth.ClientWeb, "")
	if err != nil || s2.User.ID != reg.User.ID {
		t.Fatalf("second sign-in: %+v %v", s2.User, err)
	}
}

func TestGoogle_EmailLinkedToOtherSub(t *testing.T) {
	f := newFixture(t)
	if _, err := f.pool.Exec(context.Background(),
		`INSERT INTO users (email, google_sub, display_name) VALUES ('g@mail.com', 'sub-old', 'G')`); err != nil {
		t.Fatal(err)
	}
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-new", Email: "g@mail.com", Name: "G"}})
	if _, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, ""); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("err = %v", err)
	}
}

func TestGoogle_InvalidTokenOrNoVerifier(t *testing.T) {
	f := newFixture(t)
	if _, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, ""); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("no verifier: err = %v", err)
	}
	f.withGoogle(fakeVerifier{})
	if _, err := f.svc.GoogleSignIn(context.Background(), "bad", "", auth.ClientWeb, ""); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("bad token: err = %v", err)
	}
}

func TestGoogle_ConcurrentFirstSignIn(t *testing.T) {
	f := newFixture(t)
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "new@mail.com", Name: "Rani"}})
	ids := make([]uuid.UUID, 2)
	errs := make([]error, 2)
	var wg sync.WaitGroup
	for i := range ids {
		wg.Add(1)
		go func() {
			defer wg.Done()
			s, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, "")
			ids[i], errs[i] = s.User.ID, err
		}()
	}
	wg.Wait()
	if errs[0] != nil || errs[1] != nil || ids[0] != ids[1] {
		t.Fatalf("ids=%v errs=%v", ids, errs)
	}
}

func TestSetPassword_GoogleOnlyUserThenLogin(t *testing.T) {
	f := newFixture(t)
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "g@mail.com", Name: "G"}})
	s, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, "")
	if err != nil {
		t.Fatal(err)
	}
	ctx := context.Background()
	if _, err := f.svc.Login(ctx, auth.LoginInput{Email: "g@mail.com", Password: goodPassword, Client: auth.ClientWeb}); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("login before SetPassword: err = %v, want ErrInvalidCredentials", err)
	}
	var ve *auth.ValidationError
	if err := f.svc.SetPassword(ctx, s.User.ID, nil, "short"); !errors.As(err, &ve) ||
		len(ve.Fields) != 1 || ve.Fields[0].Field != "newPassword" {
		t.Fatalf("weak password: err = %v", err)
	}
	if err := f.svc.SetPassword(ctx, s.User.ID, nil, goodPassword); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Login(ctx, auth.LoginInput{Email: "g@mail.com", Password: goodPassword, Client: auth.ClientWeb}); err != nil {
		t.Fatalf("login: %v", err)
	}
}

func TestSetPassword_RequiresCurrent(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	var ve *auth.ValidationError
	err := f.svc.SetPassword(context.Background(), s.User.ID, nil, "another good password 7")
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "currentPassword", Code: "REQUIRED"}) {
		t.Fatalf("err = %v", err)
	}
}

func TestSetPassword_WrongCurrent(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	ctx := context.Background()
	wrong := "not the password 99"
	if err := f.svc.SetPassword(ctx, s.User.ID, &wrong, "another good password 7"); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("err = %v", err)
	}
	cur := goodPassword
	if err := f.svc.SetPassword(ctx, s.User.ID, &cur, "another good password 7"); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Login(ctx, auth.LoginInput{Email: "user@mail.com", Password: "another good password 7", Client: auth.ClientWeb}); err != nil {
		t.Fatalf("login with new password: %v", err)
	}
}

func TestSetPassword_Demo(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	exp := f.now.Add(time.Hour)
	var u store.User
	err := withTx(ctx, f.pool, func(q *store.Queries) error {
		var err error
		u, err = q.CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName: "Demo", DemoExpiresAt: &exp})
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	if err := f.svc.SetPassword(ctx, u.ID, nil, goodPassword); !errors.Is(err, auth.ErrDemoRestricted) {
		t.Fatalf("err = %v", err)
	}
}

// Two changes that both present the same current password: the row lock makes the second one
// check against the first one's new hash, so exactly one succeeds.
func TestSetPassword_ConcurrentChangeRejectsStaleCurrent(t *testing.T) {
	ctx := context.Background()
	f := newFixture(t)
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	errs := make([]error, 2)
	var wg sync.WaitGroup
	for i := range errs {
		wg.Add(1)
		go func() {
			defer wg.Done()
			cur := goodPassword
			errs[i] = f.svc.SetPassword(ctx, s.User.ID, &cur, "another good password "+string(rune('a'+i)))
		}()
	}
	wg.Wait()
	ok, rejected := 0, 0
	for _, err := range errs {
		switch {
		case err == nil:
			ok++
		case errors.Is(err, auth.ErrInvalidCredentials):
			rejected++
		default:
			t.Fatalf("unexpected err: %v", err)
		}
	}
	if ok != 1 || rejected != 1 {
		t.Fatalf("ok=%d rejected=%d, want 1 and 1", ok, rejected)
	}
}
