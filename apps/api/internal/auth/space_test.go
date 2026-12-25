package auth_test

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

func (f *fixture) space(t *testing.T, userID uuid.UUID, name string) auth.Space {
	t.Helper()
	s, err := f.svc.CreateSpace(context.Background(), userID, name)
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func TestCreateSpace_ListsMainFirst(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	me := f.register(t, "a@mail.com", auth.ClientAndroid).User
	made := f.space(t, me.ID, "  Usaha ")
	if made.Name == nil || *made.Name != "Usaha" || made.IsOnboarded {
		t.Fatalf("space: %+v", made)
	}
	// The list is the same read from the main Space or from another one.
	for _, from := range []uuid.UUID{me.ID, made.ID} {
		got, err := f.svc.Spaces(ctx, from)
		if err != nil {
			t.Fatal(err)
		}
		if len(got) != 2 || got[0].ID != me.ID || got[0].Name != nil || got[1].ID != made.ID {
			t.Fatalf("spaces from %v: %+v", from, got)
		}
	}
	// A Space made inside a Space hangs under the main one, not under it.
	f.space(t, made.ID, "Keluarga")
	if got, _ := f.svc.Spaces(ctx, me.ID); len(got) != 3 {
		t.Fatalf("spaces: %+v", got)
	}
}

func TestCreateSpace_Rejects(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	me := f.register(t, "a@mail.com", auth.ClientAndroid).User
	var ve *auth.ValidationError
	if _, err := f.svc.CreateSpace(ctx, me.ID, "  "); !errors.As(err, &ve) {
		t.Fatalf("empty name: %v", err)
	}
	for i := 1; i < auth.LimitSpaces; i++ {
		f.space(t, me.ID, string(rune('A'+i)))
	}
	if _, err := f.svc.CreateSpace(ctx, me.ID, "Lebih"); !errors.Is(err, auth.ErrSpaceLimit) {
		t.Fatalf("limit: %v", err)
	}
	var demo uuid.UUID
	if err := f.pool.QueryRow(ctx, `INSERT INTO users (display_name, role, is_demo, demo_expires_at)
		VALUES ('Demo', 'DEMO', true, $1) RETURNING id`, f.now.Add(time.Hour)).Scan(&demo); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.CreateSpace(ctx, demo, "Usaha"); !errors.Is(err, auth.ErrDemoRestricted) {
		t.Fatalf("demo: %v", err)
	}
}

func TestSwitchSpace_MovesTheSession(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	sess := f.register(t, "a@mail.com", auth.ClientAndroid)
	sp := f.space(t, sess.User.ID, "Usaha")

	in, err := f.svc.SwitchSpace(ctx, sess.RefreshToken, sp.ID, auth.ClientAndroid, "ua")
	if err != nil {
		t.Fatal(err)
	}
	if id, err := f.tokens.ParseAccess(in.AccessToken); err != nil || id != sp.ID {
		t.Fatalf("access token for %v, err %v", id, err)
	}
	if in.User.SpaceName == nil || *in.User.SpaceName != "Usaha" || in.User.DisplayName != "Rani" {
		t.Fatalf("profile: %+v", in.User)
	}
	// The old token is spent; the new one refreshes inside the Space.
	if _, err := f.svc.Refresh(ctx, sess.RefreshToken, auth.ClientAndroid, "ua"); err == nil {
		t.Fatal("the old refresh token still works")
	}
	next, err := f.svc.Refresh(ctx, in.RefreshToken, auth.ClientAndroid, "ua")
	if err != nil || next.User.ID != sp.ID {
		t.Fatalf("refresh in space: %v %v", next.User.ID, err)
	}
	back, err := f.svc.SwitchSpace(ctx, next.RefreshToken, sess.User.ID, auth.ClientAndroid, "ua")
	if err != nil || back.User.ID != sess.User.ID || back.User.SpaceName != nil {
		t.Fatalf("back: %+v %v", back.User, err)
	}
}

func TestSwitchSpace_ForeignSpaceKeepsTheSession(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	a := f.register(t, "a@mail.com", auth.ClientAndroid)
	b := f.register(t, "b@mail.com", auth.ClientAndroid)
	theirs := f.space(t, b.User.ID, "Usaha")
	for _, id := range []uuid.UUID{theirs.ID, b.User.ID, uuid.New()} {
		if _, err := f.svc.SwitchSpace(ctx, a.RefreshToken, id, auth.ClientAndroid, "ua"); !errors.Is(err, auth.ErrSpaceNotFound) {
			t.Fatalf("switch to %v: %v", id, err)
		}
	}
	if _, err := f.svc.Refresh(ctx, a.RefreshToken, auth.ClientAndroid, "ua"); err != nil {
		t.Fatalf("own session after a refused switch: %v", err)
	}
}

func TestSpace_FollowsTheOwner(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	sess := f.register(t, "a@mail.com", auth.ClientAndroid)
	sp := f.space(t, sess.User.ID, "Usaha")
	in, err := f.svc.SwitchSpace(ctx, sess.RefreshToken, sp.ID, auth.ClientAndroid, "ua")
	if err != nil {
		t.Fatal(err)
	}
	pw := goodPassword
	// The login belongs to the main Space.
	if err := f.svc.DeleteAccount(ctx, sp.ID, auth.DeleteInput{Password: &pw}); !errors.Is(err, auth.ErrSpaceRestricted) {
		t.Fatalf("delete inside a Space: %v", err)
	}
	if err := f.svc.SetPassword(ctx, sp.ID, nil, "another horse battery 43"); !errors.Is(err, auth.ErrSpaceRestricted) {
		t.Fatalf("password inside a Space: %v", err)
	}
	if err := f.svc.DeleteAccount(ctx, sess.User.ID, auth.DeleteInput{Password: &pw}); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Refresh(ctx, in.RefreshToken, auth.ClientAndroid, "ua"); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("refresh after delete: %v", err)
	}
	var left int
	if err := f.pool.QueryRow(ctx, `SELECT count(*) FROM users`).Scan(&left); err != nil || left != 0 {
		t.Fatalf("users left: %d %v", left, err)
	}
}
