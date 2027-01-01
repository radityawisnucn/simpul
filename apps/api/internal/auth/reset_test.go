package auth_test

import (
	"bytes"
	"context"
	"errors"
	"log/slog"
	"regexp"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/mail"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type fakeMailer struct {
	mu   sync.Mutex
	sent []mail.Message
	err  error
}

func (m *fakeMailer) Send(_ context.Context, msg mail.Message) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.sent = append(m.sent, msg)
	return m.err
}

var sixDigits = regexp.MustCompile(`\b\d{6}\b`)

func (f *fixture) withMailer() *fakeMailer {
	m := &fakeMailer{}
	f.svc.WithMailer(m)
	return m
}

// requestCode asks for a reset and returns the code from the last mail. It first advances the
// clock by a second so each OTP gets a distinct created_at and "newest" is well defined.
func (f *fixture) requestCode(t *testing.T, m *fakeMailer, email string) string {
	t.Helper()
	*f.now = f.now.Add(time.Second)
	n := len(m.sent)
	if err := f.svc.RequestPasswordReset(context.Background(), email); err != nil {
		t.Fatal(err)
	}
	if len(m.sent) != n+1 {
		t.Fatalf("mails sent = %d, want %d", len(m.sent), n+1)
	}
	code := sixDigits.FindString(m.sent[n].Text)
	if code == "" {
		t.Fatalf("no 6-digit code in %q", m.sent[n].Text)
	}
	return code
}

func (f *fixture) otpCount(t *testing.T, userID uuid.UUID) int {
	t.Helper()
	var n int
	if err := f.pool.QueryRow(context.Background(),
		`SELECT count(*) FROM password_reset_otps WHERE user_id = $1`, userID).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

const newPassword = "brand new password 77"

func TestRequestReset_SendsOneMailInUserLocale(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	f.register(t, "id@mail.com", auth.ClientWeb)
	en := f.register(t, "en@mail.com", auth.ClientWeb)
	if _, err := f.pool.Exec(context.Background(), `UPDATE users SET locale = 'en' WHERE id = $1`, en.User.ID); err != nil {
		t.Fatal(err)
	}

	f.requestCode(t, m, " ID@mail.com ")
	f.requestCode(t, m, "en@mail.com")

	id, eng := m.sent[0], m.sent[1]
	if id.To != "id@mail.com" || id.Subject != "Kode reset kata sandi Simpul" || !strings.Contains(id.Text, "berlaku 10 menit") {
		t.Fatalf("id mail = %+v", id)
	}
	if eng.To != "en@mail.com" || eng.Subject != "Your Simpul password reset code" || !strings.Contains(eng.Text, "valid for 10 minutes") {
		t.Fatalf("en mail = %+v", eng)
	}
	var hash string
	if err := f.pool.QueryRow(context.Background(),
		`SELECT code_hash FROM password_reset_otps WHERE user_id = $1`, en.User.ID).Scan(&hash); err != nil {
		t.Fatal(err)
	}
	if len(hash) != 64 || strings.Contains(hash, sixDigits.FindString(eng.Text)) {
		t.Fatalf("code_hash = %q", hash)
	}
}

func TestRequestReset_UnknownEmailSendsNothing(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	if err := f.svc.RequestPasswordReset(context.Background(), "nobody@mail.com"); err != nil {
		t.Fatal(err)
	}
	if len(m.sent) != 0 {
		t.Fatalf("sent = %v", m.sent)
	}
}

func TestRequestReset_InvalidEmail(t *testing.T) {
	f := newFixture(t)
	var ve *auth.ValidationError
	err := f.svc.RequestPasswordReset(context.Background(), "not-an-email")
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "email", Code: "INVALID"}) {
		t.Fatalf("err = %v", err)
	}
}

func TestRequestReset_FourthInAnHourCreatesNothing(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	for range 3 {
		f.requestCode(t, m, "user@mail.com")
	}
	if err := f.svc.RequestPasswordReset(context.Background(), "user@mail.com"); err != nil {
		t.Fatal(err)
	}
	if len(m.sent) != 3 || f.otpCount(t, s.User.ID) != 3 {
		t.Fatalf("sent = %d, rows = %d", len(m.sent), f.otpCount(t, s.User.ID))
	}
}

func TestRequestReset_ConcurrentRequestsStayWithinLimit(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	errs := make([]error, 10)
	var wg sync.WaitGroup
	for i := range errs {
		wg.Go(func() { errs[i] = f.svc.RequestPasswordReset(context.Background(), "user@mail.com") })
	}
	wg.Wait()
	if err := errors.Join(errs...); err != nil {
		t.Fatal(err)
	}
	if len(m.sent) != 3 || f.otpCount(t, s.User.ID) != 3 {
		t.Fatalf("sent = %d, rows = %d", len(m.sent), f.otpCount(t, s.User.ID))
	}
}

func TestRequestReset_LimitWindowSlidesWithClock(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	for range 3 {
		f.requestCode(t, m, "user@mail.com")
	}
	*f.now = f.now.Add(61 * time.Minute)
	f.requestCode(t, m, "user@mail.com")
	if n := f.otpCount(t, s.User.ID); n != 4 {
		t.Fatalf("rows = %d", n)
	}
}

func TestRequestReset_MailFailureIsNotAnError(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	m.err = errors.New("smtp down")
	var logs bytes.Buffer
	f.svc.WithLogger(slog.New(slog.NewJSONHandler(&logs, nil)))
	f.register(t, "user@mail.com", auth.ClientWeb)
	if err := f.svc.RequestPasswordReset(context.Background(), "user@mail.com"); err != nil {
		t.Fatalf("err = %v", err)
	}
	code := sixDigits.FindString(m.sent[0].Text)
	if out := logs.String(); !strings.Contains(out, "password reset mail failed") ||
		strings.Contains(out, "user@mail.com") || strings.Contains(out, code) {
		t.Fatalf("log = %s", out)
	}
}

// TC-API-006
func TestReset_FiveWrongThenRight(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	f.register(t, "user@mail.com", auth.ClientWeb)
	code := f.requestCode(t, m, "user@mail.com")
	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}
	ctx := context.Background()
	for i := range 5 {
		if err := f.svc.ResetPassword(ctx, "user@mail.com", wrong, newPassword); !errors.Is(err, auth.ErrOTPInvalid) {
			t.Fatalf("attempt %d: err = %v", i+1, err)
		}
	}
	if err := f.svc.ResetPassword(ctx, "user@mail.com", code, newPassword); !errors.Is(err, auth.ErrOTPInvalid) {
		t.Fatalf("right code after lockout: err = %v", err)
	}
	code = f.requestCode(t, m, "user@mail.com")
	if err := f.svc.ResetPassword(ctx, "user@mail.com", code, newPassword); err != nil {
		t.Fatalf("new code: %v", err)
	}
}

func TestReset_ExpiredAfterTenMinutes(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	f.register(t, "user@mail.com", auth.ClientWeb)
	code := f.requestCode(t, m, "user@mail.com")
	*f.now = f.now.Add(10 * time.Minute)
	if err := f.svc.ResetPassword(context.Background(), "user@mail.com", code, newPassword); !errors.Is(err, auth.ErrOTPInvalid) {
		t.Fatalf("err = %v", err)
	}
}

func TestReset_UsedCodeCannotBeReused(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	f.register(t, "user@mail.com", auth.ClientWeb)
	code := f.requestCode(t, m, "user@mail.com")
	ctx := context.Background()
	if err := f.svc.ResetPassword(ctx, "user@mail.com", code, newPassword); err != nil {
		t.Fatal(err)
	}
	if err := f.svc.ResetPassword(ctx, "user@mail.com", code, "another new password 88"); !errors.Is(err, auth.ErrOTPInvalid) {
		t.Fatalf("err = %v", err)
	}
}

func TestReset_UnknownEmailOrNoCode(t *testing.T) {
	f := newFixture(t)
	f.register(t, "user@mail.com", auth.ClientWeb)
	ctx := context.Background()
	for _, email := range []string{"nobody@mail.com", "user@mail.com"} {
		if err := f.svc.ResetPassword(ctx, email, "123456", newPassword); !errors.Is(err, auth.ErrOTPInvalid) {
			t.Fatalf("%s: err = %v", email, err)
		}
	}
}

func TestReset_RevokesRefreshTokensAndNewPasswordLogsIn(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	code := f.requestCode(t, m, "user@mail.com")
	ctx := context.Background()
	if err := f.svc.ResetPassword(ctx, "user@mail.com", code, newPassword); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Refresh(ctx, s.RefreshToken, auth.ClientWeb, ""); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("refresh: err = %v", err)
	}
	if _, err := f.svc.Login(ctx, auth.LoginInput{Email: "user@mail.com", Password: goodPassword, Client: auth.ClientWeb}); !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("old password: err = %v", err)
	}
	if _, err := f.svc.Login(ctx, auth.LoginInput{Email: "user@mail.com", Password: newPassword, Client: auth.ClientWeb}); err != nil {
		t.Fatalf("new password: %v", err)
	}
}

func TestReset_WeakPassword(t *testing.T) {
	f := newFixture(t)
	var ve *auth.ValidationError
	err := f.svc.ResetPassword(context.Background(), "user@mail.com", "123456", "short")
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "newPassword", Code: "TOO_SHORT"}) {
		t.Fatalf("err = %v", err)
	}
}

func (f *fixture) auditRow(t *testing.T, userID uuid.UUID, action string) (entity string, entityID uuid.UUID, requestID *string) {
	t.Helper()
	if err := f.pool.QueryRow(context.Background(),
		`SELECT entity, entity_id, request_id FROM audit_log WHERE user_id = $1 AND action = $2`,
		userID, action).Scan(&entity, &entityID, &requestID); err != nil {
		t.Fatalf("audit %s: %v", action, err)
	}
	return entity, entityID, requestID
}

func TestReset_WritesAuditWithRequestID(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	code := f.requestCode(t, m, "user@mail.com")
	ctx := platform.WithRequestID(context.Background(), "req-123")
	if err := f.svc.ResetPassword(ctx, "user@mail.com", code, newPassword); err != nil {
		t.Fatal(err)
	}
	entity, entityID, rid := f.auditRow(t, s.User.ID, "PASSWORD_RESET")
	if entity != "user" || entityID != s.User.ID || rid == nil || *rid != "req-123" {
		t.Fatalf("audit = %s %v %v", entity, entityID, rid)
	}
}

func TestSetPassword_WritesPasswordChangedAudit(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "user@mail.com", auth.ClientWeb)
	cur := goodPassword
	if err := f.svc.SetPassword(context.Background(), s.User.ID, &cur, newPassword); err != nil {
		t.Fatal(err)
	}
	entity, entityID, rid := f.auditRow(t, s.User.ID, "PASSWORD_CHANGED")
	if entity != "user" || entityID != s.User.ID || rid != nil {
		t.Fatalf("audit = %s %v %v", entity, entityID, rid)
	}
}

func TestResetPassword_EndsTheSessionsOfEverySpace(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	sess := f.register(t, "a@mail.com", auth.ClientAndroid)
	sp := f.space(t, sess.User.ID, "Usaha")
	in, err := f.svc.SwitchSpace(ctx, sess.RefreshToken, sp.ID, auth.ClientAndroid, "ua")
	if err != nil {
		t.Fatal(err)
	}
	now := *f.now
	q := store.New(f.pool)
	if err := q.RevokeAllUserRefresh(ctx, store.RevokeAllUserRefreshParams{UserID: sess.User.ID, RevokedAt: &now}); err != nil {
		t.Fatal(err)
	}
	if _, err := f.svc.Refresh(ctx, in.RefreshToken, auth.ClientAndroid, "ua"); !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("a Space session outlived the reset: %v", err)
	}
}
