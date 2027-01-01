package auth

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	netmail "net/mail"
	"strings"
	"sync"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/mail"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type Client string

const (
	ClientAndroid Client = "android"
	ClientWeb     Client = "web"
)

const (
	maxEmailLen       = 254
	maxDisplayNameLen = 60
	maxUserAgentLen   = 200
)

type Session struct {
	AccessToken      string
	AccessExpiresAt  time.Time
	RefreshToken     string
	RefreshExpiresAt time.Time
	User             Profile
}

type RegisterInput struct {
	Email, Password, DisplayName string
	Client                       Client
	UserAgent                    string
	// DemoToken is the access token of a demo whose data comes along; empty for none.
	DemoToken string
}

type LoginInput struct {
	Email, Password string
	Client          Client
	UserAgent       string
	DemoToken       string // see RegisterInput
}

type Service struct {
	pool   *pgxpool.Pool
	tokens *Tokens
	now    func() time.Time
	google GoogleVerifier
	mailer mail.Mailer
	log    *slog.Logger
}

func NewService(pool *pgxpool.Pool, tokens *Tokens, now func() time.Time) *Service {
	return &Service{pool: pool, tokens: tokens, now: now}
}

// WithGoogle enables GoogleSignIn; without it every Google sign-in is rejected.
func (s *Service) WithGoogle(v GoogleVerifier) *Service {
	s.google = v
	return s
}

// WithMailer enables password reset mail; without it reset codes are created but never sent.
func (s *Service) WithMailer(m mail.Mailer) *Service {
	s.mailer = m
	return s
}

// WithLogger reports reset mail failures; without it they are dropped silently.
func (s *Service) WithLogger(l *slog.Logger) *Service {
	s.log = l
	return s
}

// dummyHash lets Login spend the same argon2 time for unknown users as for real ones.
var dummyHash = sync.OnceValue(func() string {
	h, err := HashPassword("simpul-dummy-password-for-timing")
	if err != nil {
		panic(err)
	}
	return h
})

func normalizeEmail(s string) string { return strings.ToLower(strings.TrimSpace(s)) }

func validEmail(e string) bool {
	if e == "" || len(e) > maxEmailLen {
		return false
	}
	a, err := netmail.ParseAddress(e)
	return err == nil && a.Address == e
}

func (s *Service) Register(ctx context.Context, in RegisterInput) (Session, error) {
	email := normalizeEmail(in.Email)
	name := strings.TrimSpace(in.DisplayName)

	var ve ValidationError
	if !validEmail(email) {
		ve.Fields = append(ve.Fields, FieldError{"email", "INVALID"})
	}
	switch n := utf8.RuneCountInString(name); {
	case n == 0:
		ve.Fields = append(ve.Fields, FieldError{"displayName", "REQUIRED"})
	case n > maxDisplayNameLen:
		ve.Fields = append(ve.Fields, FieldError{"displayName", "TOO_LONG"})
	}
	if code := PasswordProblem(in.Password); code != "" {
		ve.Fields = append(ve.Fields, FieldError{"password", code})
	}
	if len(ve.Fields) > 0 {
		return Session{}, &ve
	}

	hash, err := HashPassword(in.Password)
	if err != nil {
		return Session{}, fmt.Errorf("auth: hash password: %w", err)
	}

	var sess Session
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		// shortcut: the Free Funds envelope (FR-ENV-01) is added here once the envelopes table exists (TKT-09).
		u, err := q.CreateUser(ctx, store.CreateUserParams{Email: &email, PasswordHash: &hash, DisplayName: name})
		if err != nil {
			return err
		}
		if u, err = s.keepDemo(ctx, q, u, in.DemoToken, s.now()); err != nil {
			return err
		}
		sess, err = s.IssueSession(ctx, q, u, in.Client, in.UserAgent)
		return err
	})
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" && pgErr.ConstraintName == "users_email_key" {
		return Session{}, ErrEmailTaken
	}
	if err != nil {
		return Session{}, fmt.Errorf("auth: register: %w", err)
	}
	return sess, nil
}

func (s *Service) Login(ctx context.Context, in LoginInput) (Session, error) {
	email := normalizeEmail(in.Email)
	u, err := store.New(s.pool).GetUserByEmail(ctx, &email)
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return Session{}, fmt.Errorf("auth: login: %w", err)
	}
	known := err == nil && u.PasswordHash != nil
	encoded := dummyHash()
	if known {
		encoded = *u.PasswordHash
	}
	ok, verr := VerifyPassword(encoded, in.Password)
	if verr != nil || !ok || !known {
		return Session{}, ErrInvalidCredentials
	}

	var sess Session
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := s.keepDemo(ctx, q, u, in.DemoToken, s.now())
		if err != nil {
			return err
		}
		sess, err = s.IssueSession(ctx, q, u, in.Client, in.UserAgent)
		return err
	})
	if err != nil {
		return Session{}, fmt.Errorf("auth: login: %w", err)
	}
	return sess, nil
}

// errGoogleRace means a concurrent sign-in for the same identity inserted or linked first.
var errGoogleRace = errors.New("auth: concurrent google sign-in")

// GoogleSignIn signs in by Google sub, else links the account with the same email,
// else creates a Google-only user. demoToken is as in RegisterInput.
func (s *Service) GoogleSignIn(ctx context.Context, idToken, demoToken string, c Client, ua string) (Session, error) {
	if s.google == nil {
		return Session{}, ErrInvalidCredentials
	}
	id, err := s.google.Verify(ctx, idToken)
	if err != nil {
		return Session{}, ErrInvalidCredentials
	}
	sess, err := s.googleSignIn(ctx, id, demoToken, c, ua)
	if errors.Is(err, errGoogleRace) {
		// The winner has committed, so a second lookup finds its row.
		sess, err = s.googleSignIn(ctx, id, demoToken, c, ua)
	}
	if err != nil {
		return Session{}, fmt.Errorf("auth: google sign-in: %w", err)
	}
	return sess, nil
}

func (s *Service) googleSignIn(ctx context.Context, id GoogleIdentity, demoToken string, c Client, ua string) (Session, error) {
	var sess Session
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := googleUser(ctx, q, id, s.now())
		if err != nil {
			return err
		}
		if u, err = s.keepDemo(ctx, q, u, demoToken, s.now()); err != nil {
			return err
		}
		sess, err = s.IssueSession(ctx, q, u, c, ua)
		return err
	})
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" &&
		(pgErr.ConstraintName == "users_email_key" || pgErr.ConstraintName == "users_google_sub_key") {
		return Session{}, errGoogleRace
	}
	return sess, err
}

func googleUser(ctx context.Context, q *store.Queries, id GoogleIdentity, now time.Time) (store.User, error) {
	u, err := q.GetUserByGoogleSub(ctx, &id.Sub)
	if !errors.Is(err, pgx.ErrNoRows) {
		return u, err
	}
	u, err = q.GetUserByEmail(ctx, &id.Email)
	switch {
	case errors.Is(err, pgx.ErrNoRows):
		return q.CreateGoogleUser(ctx, store.CreateGoogleUserParams{
			Email: &id.Email, GoogleSub: &id.Sub, DisplayName: googleDisplayName(id),
		})
	case err != nil:
		return store.User{}, err
	case u.GoogleSub != nil && *u.GoogleSub == id.Sub:
		return u, nil // committed by a concurrent sign-in after the sub lookup
	case u.GoogleSub != nil:
		return store.User{}, ErrInvalidCredentials
	}
	u, err = q.LinkGoogleSub(ctx, store.LinkGoogleSubParams{ID: u.ID, GoogleSub: &id.Sub})
	if errors.Is(err, pgx.ErrNoRows) {
		return store.User{}, errGoogleRace
	}
	if err != nil {
		return u, err
	}
	// The password is gone (see LinkGoogleSub); end every session opened before the link too.
	return u, q.RevokeAllUserRefresh(ctx, store.RevokeAllUserRefreshParams{UserID: u.ID, RevokedAt: &now})
}

// googleDisplayName is the Google name trimmed to 60 runes, or the email local part.
func googleDisplayName(id GoogleIdentity) string {
	name := strings.TrimSpace(id.Name)
	if name == "" {
		name, _, _ = strings.Cut(id.Email, "@")
	}
	if r := []rune(name); len(r) > maxDisplayNameLen {
		name = string(r[:maxDisplayNameLen])
	}
	return name
}

// SetPassword sets or changes the password. A user who already has one must give it as current.
func (s *Service) SetPassword(ctx context.Context, userID uuid.UUID, current *string, newPassword string) error {
	u, err := store.New(s.pool).GetUserByID(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return ErrUnauthenticated
	}
	if err != nil {
		return fmt.Errorf("auth: set password: %w", err)
	}
	if u.IsDemo {
		return ErrDemoRestricted
	}
	if u.OwnerUserID != nil {
		return ErrSpaceRestricted
	}
	var ve ValidationError
	if u.PasswordHash != nil && current == nil {
		ve.Fields = append(ve.Fields, FieldError{"currentPassword", "REQUIRED"})
	}
	if code := PasswordProblem(newPassword); code != "" {
		ve.Fields = append(ve.Fields, FieldError{"newPassword", code})
	}
	if len(ve.Fields) > 0 {
		return &ve
	}
	hash, err := HashPassword(newPassword)
	if err != nil {
		return fmt.Errorf("auth: hash password: %w", err)
	}
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		// Check the current password against the hash read under the row lock, not the one above.
		if err := q.LockUserForUpdate(ctx, userID); err != nil {
			return err
		}
		u, err := q.GetUserByID(ctx, userID)
		if err != nil {
			return err
		}
		if u.PasswordHash != nil {
			if current == nil {
				return ErrInvalidCredentials // a password appeared since the read above
			}
			if ok, err := VerifyPassword(*u.PasswordHash, *current); err != nil || !ok {
				return ErrInvalidCredentials
			}
		}
		if err := q.UpdatePasswordHash(ctx, store.UpdatePasswordHashParams{ID: u.ID, PasswordHash: &hash}); err != nil {
			return err
		}
		return writeAudit(ctx, q, &u.ID, auditPasswordChanged, auditEntityUser, &u.ID)
	})
	if errors.Is(err, ErrInvalidCredentials) {
		return err
	}
	if err != nil {
		return fmt.Errorf("auth: set password: %w", err)
	}
	return nil
}

// Refresh rotates a refresh token. Presenting an already rotated token revokes the whole family.
func (s *Service) Refresh(ctx context.Context, raw string, c Client, ua string) (Session, error) {
	return s.rotate(ctx, raw, c, ua, nil)
}

// rotate spends a refresh token for a new session: of the same user, or of the Space `to` of the
// same login. A Space that is not the login's leaves the token unspent.
func (s *Service) rotate(ctx context.Context, raw string, c Client, ua string, to *uuid.UUID) (Session, error) {
	var sess Session
	var reused bool
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		rt, err := q.GetRefreshTokenForUpdate(ctx, HashRefreshToken(raw))
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrUnauthenticated
		}
		if err != nil {
			return err
		}
		now := s.now()
		if rt.RotatedAt != nil {
			// Commit the revocation, then report the reuse.
			reused = true
			return q.RevokeRefreshFamily(ctx, store.RevokeRefreshFamilyParams{FamilyID: rt.FamilyID, RevokedAt: &now, UserID: rt.UserID})
		}
		if rt.RevokedAt != nil || !rt.ExpiresAt.After(now) || rt.Client != string(c) {
			return ErrUnauthenticated
		}
		u, err := q.GetUserByID(ctx, rt.UserID)
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrUnauthenticated
		}
		if err != nil {
			return err
		}
		if u.IsDemo && u.DemoExpiresAt != nil && !u.DemoExpiresAt.After(now) {
			return ErrUnauthenticated
		}
		family := rt.FamilyID
		if to != nil && *to != u.ID {
			if u, err = q.GetSpace(ctx, store.GetSpaceParams{ID: *to, MainID: mainID(u)}); errors.Is(err, pgx.ErrNoRows) {
				return ErrSpaceNotFound
			} else if err != nil {
				return err
			}
			// A family belongs to one user_id, which is how reuse and logout revoke it.
			family = uuid.New()
		}
		if err := q.MarkRefreshRotated(ctx, store.MarkRefreshRotatedParams{ID: rt.ID, RotatedAt: &now, UserID: rt.UserID}); err != nil {
			return err
		}
		sess, err = s.issue(ctx, q, u, family, c, ua)
		return err
	})
	if err != nil {
		if errors.Is(err, ErrUnauthenticated) || errors.Is(err, ErrSpaceNotFound) {
			return Session{}, err
		}
		return Session{}, fmt.Errorf("auth: refresh: %w", err)
	}
	if reused {
		return Session{}, ErrRefreshReused
	}
	return sess, nil
}

// Logout revokes the token's family. An unknown token is not an error.
func (s *Service) Logout(ctx context.Context, raw string) error {
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		rt, err := q.GetRefreshTokenForUpdate(ctx, HashRefreshToken(raw))
		if errors.Is(err, pgx.ErrNoRows) {
			return nil
		}
		if err != nil {
			return err
		}
		now := s.now()
		return q.RevokeRefreshFamily(ctx, store.RevokeRefreshFamilyParams{FamilyID: rt.FamilyID, RevokedAt: &now, UserID: rt.UserID})
	})
	if err != nil {
		return fmt.Errorf("auth: logout: %w", err)
	}
	return nil
}

func (s *Service) Me(ctx context.Context, userID uuid.UUID) (Profile, error) {
	u, err := store.New(s.pool).GetUserByID(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Profile{}, ErrUnauthenticated
	}
	if err != nil {
		return Profile{}, fmt.Errorf("auth: me: %w", err)
	}
	if u.IsDemo && u.DemoExpiresAt != nil && !u.DemoExpiresAt.After(s.now()) {
		return Profile{}, ErrUnauthenticated
	}
	return ProfileFromUser(u), nil
}

// IssueSession starts a new token family for u inside the caller's transaction.
func (s *Service) IssueSession(ctx context.Context, q *store.Queries, u store.User, c Client, ua string) (Session, error) {
	return s.issue(ctx, q, u, uuid.New(), c, ua)
}

func (s *Service) issue(ctx context.Context, q *store.Queries, u store.User, family uuid.UUID, c Client, ua string) (Session, error) {
	access, accessExp, err := s.tokens.IssueAccess(u.ID)
	if err != nil {
		return Session{}, fmt.Errorf("auth: issue access: %w", err)
	}
	raw, hash, err := NewRefreshToken()
	if err != nil {
		return Session{}, fmt.Errorf("auth: issue refresh: %w", err)
	}
	now := s.now()
	exp := now.Add(RefreshTTL)
	if r := []rune(ua); len(r) > maxUserAgentLen {
		ua = string(r[:maxUserAgentLen])
	}
	var uaPtr *string
	if ua != "" {
		uaPtr = &ua
	}
	if err := q.CreateRefreshToken(ctx, store.CreateRefreshTokenParams{
		UserID: u.ID, FamilyID: family, TokenHash: hash, Client: string(c),
		IssuedAt: now, ExpiresAt: exp, UserAgent: uaPtr,
	}); err != nil {
		return Session{}, fmt.Errorf("auth: store refresh: %w", err)
	}
	return Session{
		AccessToken: access, AccessExpiresAt: accessExp,
		RefreshToken: raw, RefreshExpiresAt: exp,
		User: ProfileFromUser(u),
	}, nil
}
