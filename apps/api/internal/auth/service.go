package auth

import (
	"context"
	"errors"
	"fmt"
	"net/mail"
	"strings"
	"sync"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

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
}

type LoginInput struct {
	Email, Password string
	Client          Client
	UserAgent       string
}

type Service struct {
	pool   *pgxpool.Pool
	tokens *Tokens
	now    func() time.Time
}

func NewService(pool *pgxpool.Pool, tokens *Tokens, now func() time.Time) *Service {
	return &Service{pool: pool, tokens: tokens, now: now}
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
	a, err := mail.ParseAddress(e)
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
		var err error
		sess, err = s.IssueSession(ctx, q, u, in.Client, in.UserAgent)
		return err
	})
	if err != nil {
		return Session{}, fmt.Errorf("auth: login: %w", err)
	}
	return sess, nil
}

// Refresh rotates a refresh token. Presenting an already rotated token revokes the whole family.
func (s *Service) Refresh(ctx context.Context, raw string, c Client, ua string) (Session, error) {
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
		if err := q.MarkRefreshRotated(ctx, store.MarkRefreshRotatedParams{ID: rt.ID, RotatedAt: &now, UserID: rt.UserID}); err != nil {
			return err
		}
		sess, err = s.issue(ctx, q, u, rt.FamilyID, c, ua)
		return err
	})
	if err != nil {
		if errors.Is(err, ErrUnauthenticated) {
			return Session{}, ErrUnauthenticated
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
