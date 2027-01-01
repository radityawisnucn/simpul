package auth_test

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// demo is a demo user, set up or not, with a session of its own.
func (f *fixture) demo(t *testing.T, onboarded bool) (uuid.UUID, auth.Session) {
	t.Helper()
	ctx := context.Background()
	var id uuid.UUID
	if err := f.pool.QueryRow(ctx, `INSERT INTO users (display_name, role, is_demo, demo_expires_at, is_onboarded, income_frequency)
		VALUES ('Demo', 'DEMO', true, $1, $2, 'DAILY') RETURNING id`, f.now.Add(time.Hour), onboarded).Scan(&id); err != nil {
		t.Fatal(err)
	}
	var sess auth.Session
	if err := platform.WithTx(ctx, f.pool, func(q *store.Queries) error {
		u, err := q.GetUserByID(ctx, id)
		if err != nil {
			return err
		}
		sess, err = f.svc.IssueSession(ctx, q, u, auth.ClientAndroid, "")
		return err
	}); err != nil {
		t.Fatal(err)
	}
	return id, sess
}

func (f *fixture) onboard(t *testing.T, id uuid.UUID) {
	t.Helper()
	if _, err := f.pool.Exec(context.Background(), `UPDATE users SET is_onboarded = true, income_frequency = 'DAILY' WHERE id = $1`, id); err != nil {
		t.Fatal(err)
	}
}

func (f *fixture) registerFrom(demo auth.Session, email string) (auth.Session, error) {
	return f.svc.Register(context.Background(), auth.RegisterInput{
		Email: email, Password: goodPassword, DisplayName: "Rani", Client: auth.ClientAndroid, DemoToken: demo.AccessToken,
	})
}

func TestRegister_KeepsTheDemo(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	id, demo := f.demo(t, true)
	usaha := f.space(t, id, "Usaha")

	s, err := f.registerFrom(demo, "rani@mail.com")
	if err != nil {
		t.Fatal(err)
	}
	// The same row, so every journal and balance is where it was.
	if s.User.ID != id || s.User.IsDemo || s.User.DemoExpiresAt != nil || !s.User.IsOnboarded || !s.User.HasPassword ||
		s.User.Role != "USER" || s.User.DisplayName != "Rani" || *s.User.Email != "rani@mail.com" {
		t.Fatalf("profile: %+v", s.User)
	}
	if p, err := f.svc.Me(ctx, usaha.ID); err != nil || p.IsDemo || p.DemoExpiresAt != nil {
		t.Fatalf("its Space: %+v %v", p, err)
	}
	if _, err := f.svc.Refresh(ctx, demo.RefreshToken, auth.ClientAndroid, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("the demo session is over: %v", err)
	}
	in, err := f.svc.Login(ctx, auth.LoginInput{Email: "rani@mail.com", Password: goodPassword, Client: auth.ClientWeb})
	if err != nil || in.User.ID != id {
		t.Fatalf("login: %v %v", in.User.ID, err)
	}
}

func TestRegister_EmailTakenLeavesTheDemo(t *testing.T) {
	f := newFixture(t)
	f.register(t, "rani@mail.com", auth.ClientAndroid)
	id, demo := f.demo(t, true)
	if _, err := f.registerFrom(demo, "rani@mail.com"); !errors.Is(err, auth.ErrEmailTaken) {
		t.Fatalf("err = %v", err)
	}
	if s, err := f.svc.Refresh(context.Background(), demo.RefreshToken, auth.ClientAndroid, ""); err != nil || s.User.ID != id || !s.User.IsDemo {
		t.Fatalf("demo: %+v %v", s.User, err)
	}
}

func TestLogin_AddsTheDemoAsASpace(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	me := f.register(t, "rani@mail.com", auth.ClientAndroid).User
	f.onboard(t, me.ID)
	mine := f.sample(t, me.ID)
	id, demo := f.demo(t, true)
	usaha, theirs := f.space(t, id, "Usaha"), f.sample(t, id)

	s, err := f.svc.Login(ctx, auth.LoginInput{
		Email: "rani@mail.com", Password: goodPassword, Client: auth.ClientAndroid, DemoToken: demo.AccessToken,
	})
	if err != nil {
		t.Fatal(err)
	}
	if s.User.ID != id || s.User.IsDemo || s.User.SpaceName == nil || *s.User.SpaceName != "Dari HP ini" {
		t.Fatalf("session is in the demo's Space: %+v", s.User)
	}
	got, err := f.svc.Spaces(ctx, me.ID)
	if err != nil {
		t.Fatal(err)
	}
	have := map[uuid.UUID]bool{}
	for _, sp := range got {
		have[sp.ID] = true
	}
	// One sample is enough: the account's own stays.
	if len(got) != 4 || !have[me.ID] || !have[mine.ID] || !have[id] || !have[usaha.ID] || have[theirs.ID] {
		t.Fatalf("spaces: %+v", got)
	}
	if p, err := f.svc.Me(ctx, usaha.ID); err != nil || p.IsDemo {
		t.Fatalf("its Space: %+v %v", p, err)
	}
}

func TestLogin_NothingSetUpAddsNoSpace(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	me := f.register(t, "rani@mail.com", auth.ClientAndroid).User
	f.onboard(t, me.ID)
	id, demo := f.demo(t, false)
	sample := f.sample(t, id)
	s, err := f.svc.Login(ctx, auth.LoginInput{
		Email: "rani@mail.com", Password: goodPassword, Client: auth.ClientAndroid, DemoToken: demo.AccessToken,
	})
	if err != nil || s.User.ID != me.ID {
		t.Fatalf("session: %+v %v", s.User, err)
	}
	if got, _ := f.svc.Spaces(ctx, me.ID); len(got) != 2 || got[1].ID != sample.ID || !got[1].IsSample {
		t.Fatalf("spaces: %+v", got)
	}
	if _, err := f.svc.Me(ctx, id); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("the empty demo is gone: %v", err)
	}
}

func TestLogin_FullAccountChangesNothing(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	me := f.register(t, "rani@mail.com", auth.ClientAndroid).User
	f.onboard(t, me.ID)
	for i := 1; i < auth.LimitSpaces; i++ {
		f.space(t, me.ID, string(rune('A'+i)))
	}
	id, demo := f.demo(t, true)
	if _, err := f.svc.Login(ctx, auth.LoginInput{
		Email: "rani@mail.com", Password: goodPassword, Client: auth.ClientAndroid, DemoToken: demo.AccessToken,
	}); !errors.Is(err, auth.ErrSpaceLimit) {
		t.Fatalf("err = %v", err)
	}
	if p, err := f.svc.Me(ctx, id); err != nil || !p.IsDemo {
		t.Fatalf("demo: %+v %v", p, err)
	}
}

func TestGoogle_KeepsTheDemo(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "new@mail.com", Name: "Rani"}})
	id, demo := f.demo(t, true)
	s, err := f.svc.GoogleSignIn(ctx, "tok", demo.AccessToken, auth.ClientAndroid, "")
	if err != nil || s.User.ID != id || !s.User.HasGoogle || s.User.IsDemo {
		t.Fatalf("%+v %v", s.User, err)
	}
	if again, err := f.svc.GoogleSignIn(ctx, "tok", "", auth.ClientAndroid, ""); err != nil || again.User.ID != id {
		t.Fatalf("again: %v %v", again.User.ID, err)
	}
}

// Only a live demo can be taken along; a token of an account never moves that account.
func TestDemoToken_Rejects(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	victim := f.register(t, "victim@mail.com", auth.ClientAndroid)
	f.onboard(t, victim.User.ID)
	expired, old := f.demo(t, true)
	if _, err := f.pool.Exec(ctx, `UPDATE users SET demo_expires_at = $2 WHERE id = $1`, expired, f.now.Add(-time.Minute)); err != nil {
		t.Fatal(err)
	}
	for what, tok := range map[string]string{"garbage": "x", "an account": victim.AccessToken, "expired": old.AccessToken} {
		var ve *auth.ValidationError
		if _, err := f.registerFrom(auth.Session{AccessToken: tok}, "new@mail.com"); !errors.As(err, &ve) || ve.Fields[0].Field != "demoToken" {
			t.Errorf("%s: %v", what, err)
		}
	}
	var n int
	if err := f.pool.QueryRow(ctx, `SELECT count(*) FROM users WHERE email = 'new@mail.com'`).Scan(&n); err != nil || n != 0 {
		t.Fatalf("no account is left behind: %d %v", n, err)
	}
}
