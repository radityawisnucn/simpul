package card

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// BR-41.
const (
	LimitUser = 50
	LimitDemo = 25
)

// Card carries the plaintext number: only its owner ever receives it (FR-CRD-06).
type Card struct {
	ID                   uuid.UUID
	Name, Number, Last4  string
	Format, Color        string
	Category             string
	Note                 *string
	IsFavorite           bool
	SortOrder            int32
	CreatedAt, UpdatedAt time.Time
}

type CreateInput struct {
	Name, Number string
	Format       *string // QR when nil
	Color        *string // DefaultColor when nil
	Category     *string // DefaultCategory when nil
	Note         *string
}

// UpdateInput patches the fields that are set; an empty Note clears it.
type UpdateInput struct {
	Name, Number, Format, Color, Note *string
	Category                          *string
	IsFavorite                        *bool
	SortOrder                         *int32
}

type Service struct {
	pool   *pgxpool.Pool
	cipher *Cipher
}

func NewService(pool *pgxpool.Pool, c *Cipher) *Service { return &Service{pool: pool, cipher: c} }

// aad ties a sealed number to its row and owner.
func aad(userID, id uuid.UUID) []byte { return append(id[:], userID[:]...) }

func last4(number string) string {
	if len(number) <= 4 { // validated ASCII, so bytes are characters
		return number
	}
	return number[len(number)-4:]
}

func (s *Service) toCard(row store.MemberCard) (Card, error) {
	number, err := s.cipher.Open(row.CardNumberEnc, aad(row.UserID, row.ID))
	if err != nil {
		return Card{}, fmt.Errorf("card %s: %w", row.ID, err)
	}
	return Card{
		ID: row.ID, Name: row.Name, Number: number, Last4: row.CardNumberLast4,
		Format: row.CodeFormat, Color: row.Color, Category: row.Category, Note: row.Note,
		IsFavorite: row.IsFavorite, SortOrder: row.SortOrder, CreatedAt: row.CreatedAt, UpdatedAt: row.UpdatedAt,
	}, nil
}

// List returns the active cards, favorites first, then the manual order (FR-CRD-05).
func (s *Service) List(ctx context.Context, userID uuid.UUID) ([]Card, error) {
	rows, err := store.New(s.pool).ListCards(ctx, userID)
	if err != nil {
		return nil, fmt.Errorf("card: list: %w", err)
	}
	out := make([]Card, len(rows))
	for i, r := range rows {
		if out[i], err = s.toCard(r); err != nil {
			return nil, fmt.Errorf("card: list: %w", err)
		}
	}
	return out, nil
}

// Create adds a card at the end of the manual order (FR-CRD-01, BR-41).
func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Card, error) {
	var out Card
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		var err error
		out, err = s.CreateTx(ctx, q, userID, in)
		return err
	})
	if err != nil {
		return Card{}, err
	}
	return out, nil
}

// CreateTx is Create inside the caller's transaction, e.g. the demo's sample data.
func (s *Service) CreateTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput) (Card, error) {
	f := Fields{Name: in.Name, Number: in.Number, Format: DefaultFormat, Color: DefaultColor, Category: DefaultCategory, Note: in.Note}
	if in.Format != nil {
		f.Format = *in.Format
	}
	if in.Color != nil {
		f.Color = *in.Color
	}
	set(&f.Category, in.Category)
	if err := f.Validate(); err != nil {
		return Card{}, err
	}
	id := uuid.New()
	enc, err := s.cipher.Seal(f.Number, aad(userID, id))
	if err != nil {
		return Card{}, err
	}
	// The user row lock serialises the limit check across concurrent creates (as for envelopes).
	if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
		return Card{}, fmt.Errorf("card: create: lock user: %w", err)
	}
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return Card{}, fmt.Errorf("card: create: get user: %w", err)
	}
	limit := int64(LimitUser)
	if user.IsDemo {
		limit = LimitDemo
	}
	n, err := q.CountActiveCards(ctx, userID)
	if err != nil {
		return Card{}, fmt.Errorf("card: create: count cards: %w", err)
	}
	if n >= limit {
		return Card{}, fmt.Errorf("card: create: %w", ErrLimitReached)
	}
	row, err := q.InsertCard(ctx, store.InsertCardParams{
		ID: id, UserID: userID, Name: f.Name, CardNumberEnc: enc, CardNumberLast4: last4(f.Number),
		CodeFormat: f.Format, Color: f.Color, Category: f.Category, Note: f.Note,
	})
	if err != nil {
		return Card{}, fmt.Errorf("card: create: %w", err)
	}
	return s.toCard(row)
}

// Update patches a card. BR-40 is checked on the merged state, so a format change tests the stored number.
func (s *Service) Update(ctx context.Context, userID, id uuid.UUID, in UpdateInput) (Card, error) {
	var out Card
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		row, err := q.LockCard(ctx, store.LockCardParams{UserID: userID, ID: id})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		if err != nil {
			return err
		}
		cur, err := s.toCard(row)
		if err != nil {
			return err
		}
		f := Fields{Name: cur.Name, Number: cur.Number, Format: cur.Format, Color: cur.Color, Category: cur.Category, Note: cur.Note}
		set(&f.Name, in.Name)
		set(&f.Number, in.Number)
		set(&f.Format, in.Format)
		set(&f.Color, in.Color)
		set(&f.Category, in.Category)
		if in.Note != nil {
			f.Note = in.Note
		}
		if err := f.Validate(); err != nil {
			return err
		}
		enc, l4 := row.CardNumberEnc, row.CardNumberLast4
		if in.Number != nil {
			if enc, err = s.cipher.Seal(f.Number, aad(userID, id)); err != nil {
				return err
			}
			l4 = last4(f.Number)
		}
		fav, order := row.IsFavorite, row.SortOrder
		if in.IsFavorite != nil {
			fav = *in.IsFavorite
		}
		if in.SortOrder != nil {
			order = *in.SortOrder
		}
		row, err = q.UpdateCard(ctx, store.UpdateCardParams{
			Name: f.Name, CardNumberEnc: enc, CardNumberLast4: l4, CodeFormat: f.Format, Color: f.Color,
			Category: f.Category, Note: f.Note, IsFavorite: fav, SortOrder: order, UserID: userID, ID: id,
		})
		if err != nil {
			return err
		}
		out, err = s.toCard(row)
		return err
	})
	if err != nil {
		return Card{}, fmt.Errorf("card: update: %w", err)
	}
	return out, nil
}

// Delete is a soft delete (FR-CRD-03); the card then counts neither in lists nor toward the limit.
func (s *Service) Delete(ctx context.Context, userID, id uuid.UUID) error {
	n, err := store.New(s.pool).DeleteCard(ctx, store.DeleteCardParams{UserID: userID, ID: id})
	if err != nil {
		return fmt.Errorf("card: delete: %w", err)
	}
	if n == 0 {
		return ErrNotFound
	}
	return nil
}

func set(dst *string, v *string) {
	if v != nil {
		*dst = *v
	}
}
