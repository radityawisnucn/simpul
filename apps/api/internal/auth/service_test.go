package auth_test

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

const goodPassword = "correct horse battery 42"

type fixture struct {
	pool   *pgxpool.Pool
	svc    *auth.Service
	tokens *auth.Tokens
	now    *time.Time
}

func newFixture(t *testing.T) *fixture {
	t.Helper()
	now := time.Date(2026, 12, 4, 9, 0, 0, 0, time.UTC)
	f := &fixture{pool: testdb.New(t), now: &now}
	clock := func() time.Time { return *f.now }
	f.tokens = auth.NewTokens([]byte("test-secret-test-secret-test-secret"), clock)
	f.svc = auth.NewService(f.pool, f.tokens, clock)
	return f
}

func (f *fixture) register(t *testing.T, email string, c auth.Client) auth.Session {
	t.Helper()
	s, err := f.svc.Register(context.Background(), auth.RegisterInput{
		Email: email, Password: goodPassword, DisplayName: "Rani", Client: c, UserAgent: "ua",
	})
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func TestRegister_CreatesUserAndSession(t *testing.T) {
	f := newFixture(t)
	s, err := f.svc.Register(context.Background(), auth.RegisterInput{
		Email: " User@Mail.COM ", Password: goodPassword, DisplayName: " Rani ", Client: auth.ClientAndroid, UserAgent: "ua",
	})
	if err != nil {
		t.Fatal(err)
	}
	if s.User.Email == nil || *s.User.Email != "user@mail.com" || !s.User.HasPassword || s.User.DisplayName != "Rani" {
		t.Fatalf("profile: %+v", s.User)
	}
	id, err := f.tokens.ParseAccess(s.AccessToken)
	if err != nil || id != s.User.ID {
		t.Fatalf("access token: id=%v err=%v", id, err)
	}
	if !s.RefreshExpiresAt.Equal(f.now.Add(auth.RefreshTTL)) {
		t.Fatalf("refresh expiry %v", s.RefreshExpiresAt)
	}
	var client string
	if err := f.pool.QueryRow(context.Background(),
		`SELECT client FROM refresh_tokens WHERE user_id = $1 AND token_hash = $2`,
		s.User.ID, auth.HashRefreshToken(s.RefreshToken)).Scan(&client); err != nil || client != "android" {
		t.Fatalf("refresh row: client=%q err=%v", client, err)
	}
}

func TestRegister_DuplicateEmail(t *testing.T) {
	f := newFixture(t)
	f.register(t, " User@Mail.COM ", auth.ClientWeb)
	_, err := f.svc.Register(context.Background(), auth.RegisterInput{
		Email: "user@mail.com", Password: goodPassword, DisplayName: "Other", Client: auth.ClientWeb,
	})
	if !errors.Is(err, auth.ErrEmailTaken) {
		t.Fatalf("err = %v", err)
	}
}

func TestRegister_ValidationCollectsFields(t *testing.T) {
	f := newFixture(t)
	_, err := f.svc.Register(context.Background(), auth.RegisterInput{
		Email: "not-an-email", Password: "short", DisplayName: "   ", Client: auth.ClientWeb,
	})
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("err = %v", err)
	}
	want := map[auth.FieldError]bool{
		{Field: "email", Code: "INVALID"}:        true,
		{Field: "displayName", Code: "REQUIRED"}: true,
		{Field: "password", Code: "TOO_SHORT"}:   true,
	}
	if len(ve.Fields) != len(want) {
		t.Fatalf("fields = %+v", ve.Fields)
	}
	for _, fe := range ve.Fields {
		if !want[fe] {
			t.Fatalf("unexpected %+v in %+v", fe, ve.Fields)
		}
	}
}

func TestLogin_GenericFailure(t *testing.T) {
	f := newFixture(t)
	f.register(t, "user@mail.com", auth.ClientWeb)
	if _, err := f.pool.Exec(context.Background(),
		`INSERT INTO users (email, google_sub, display_name) VALUES ('g@mail.com', 'sub-1', 'G')`); err != nil {
		t.Fatal(err)
	}
	ctx := context.Background()
	for name, in := range map[string]auth.LoginInput{
		"wrong password": {Email: "user@mail.com", Password: "wrong password here", Client: auth.ClientWeb},
		"unknown email":  {Email: "nobody@mail.com", Password: goodPassword, Client: auth.ClientWeb},
		"no hash":        {Email: "g@mail.com", Password: goodPassword, Client: auth.ClientWeb},
	} {
		if _, err := f.svc.Login(ctx, in); !errors.Is(err, auth.ErrInvalidCredentials) {
			t.Errorf("%s: err = %v", name, err)
		}
	}
	s, err := f.svc.Login(ctx, auth.LoginInput{Email: " USER@mail.com ", Password: goodPassword, Client: auth.ClientAndroid})
	if err != nil {
		t.Fatal(err)
	}
	if id, err := f.tokens.ParseAccess(s.AccessToken); err != nil || id != s.User.ID {
		t.Fatalf("access: %v %v", id, err)
	}
}

func TestRefresh_RotatesThenReuseRevokesFamily(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	a := f.register(t, "user@mail.com", auth.ClientWeb)
	b, err := f.svc.Refresh(ctx, a.RefreshToken, auth.ClientWeb, "ua")
	if err != nil {
		t.Fatal(err)
	}
	if b.RefreshToken == a.RefreshToken {
		t.Fatal("refresh token not rotated")
	}
	if _, err := f.svc.Refresh(ctx, a.RefreshToken, auth.ClientWeb, "ua"); !errors.Is(err, auth.ErrRefreshReused) {
		t.Fatalf("reuse: %v", err)
	}
	if _, err := f.svc.Refresh(ctx, b.RefreshToken, auth.ClientWeb, "ua"); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("family should be revoked: %v", err)
	}
}

func TestRefresh_UnknownToken(t *testing.T) {
	f := newFixture(t)
	if _, err := f.svc.Refresh(context.Background(), "nope", auth.ClientWeb, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestRefresh_Expired(t *testing.T) {
	f := newFixture(t)
	a := f.register(t, "user@mail.com", auth.ClientWeb)
	*f.now = f.now.Add(auth.RefreshTTL + time.Second)
	if _, err := f.svc.Refresh(context.Background(), a.RefreshToken, auth.ClientWeb, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestRefresh_ClientMismatch(t *testing.T) {
	f := newFixture(t)
	a := f.register(t, "user@mail.com", auth.ClientWeb)
	if _, err := f.svc.Refresh(context.Background(), a.RefreshToken, auth.ClientAndroid, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestRefresh_ExpiredDemoUser(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	exp := f.now.Add(time.Hour)
	var sess auth.Session
	err := withTx(ctx, f.pool, func(q *store.Queries) error {
		u, err := q.CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName: "Demo", DemoExpiresAt: &exp})
		if err != nil {
			return err
		}
		sess, err = f.svc.IssueSession(ctx, q, u, auth.ClientWeb, "ua")
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	*f.now = f.now.Add(2 * time.Hour)
	if _, err := f.svc.Refresh(ctx, sess.RefreshToken, auth.ClientWeb, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestMe_ExpiredDemoUser(t *testing.T) {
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
	if _, err := f.svc.Me(ctx, u.ID); err != nil {
		t.Fatalf("before expiry: %v", err)
	}
	*f.now = f.now.Add(2 * time.Hour)
	if _, err := f.svc.Me(ctx, u.ID); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestRefresh_ConcurrentSameToken(t *testing.T) {
	f := newFixture(t)
	a := f.register(t, "user@mail.com", auth.ClientWeb)
	errs := make([]error, 2)
	var wg sync.WaitGroup
	for i := range errs {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, errs[i] = f.svc.Refresh(context.Background(), a.RefreshToken, auth.ClientWeb, "")
		}()
	}
	wg.Wait()
	ok, reused := 0, 0
	for _, err := range errs {
		switch {
		case err == nil:
			ok++
		case errors.Is(err, auth.ErrRefreshReused):
			reused++
		default:
			t.Fatalf("unexpected: %v", err)
		}
	}
	if ok != 1 || reused != 1 {
		t.Fatalf("ok=%d reused=%d", ok, reused)
	}
}

func TestLogout_RevokesFamily(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	a := f.register(t, "user@mail.com", auth.ClientWeb)
	if err := f.svc.Logout(ctx, a.RefreshToken); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Refresh(ctx, a.RefreshToken, auth.ClientWeb, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestLogout_UnknownToken(t *testing.T) {
	f := newFixture(t)
	if err := f.svc.Logout(context.Background(), "nope"); err != nil {
		t.Fatal(err)
	}
}

func TestMe_DeletedUser(t *testing.T) {
	f := newFixture(t)
	if _, err := f.svc.Me(context.Background(), uuid.New()); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestMe_ReturnsProfile(t *testing.T) {
	f := newFixture(t)
	a := f.register(t, "user@mail.com", auth.ClientWeb)
	p, err := f.svc.Me(context.Background(), a.User.ID)
	if err != nil || p.ID != a.User.ID {
		t.Fatalf("p=%+v err=%v", p, err)
	}
}
