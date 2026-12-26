package httpapi

import (
	"context"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/card"
)

type CardService interface {
	Create(ctx context.Context, userID uuid.UUID, in card.CreateInput) (card.Card, error)
	List(ctx context.Context, userID uuid.UUID) ([]card.Card, error)
	Update(ctx context.Context, userID, id uuid.UUID, in card.UpdateInput) (card.Card, error)
	Delete(ctx context.Context, userID, id uuid.UUID) error
}

func toCardDTO(c card.Card) MemberCard {
	return MemberCard{
		Id: c.ID, Name: c.Name, CardNumber: c.Number, CardNumberLast4: c.Last4,
		CodeFormat: MemberCardFormat(c.Format), Color: c.Color, Category: MemberCardCategory(c.Category), Note: c.Note,
		IsFavorite: c.IsFavorite, SortOrder: c.SortOrder, CreatedAt: c.CreatedAt, UpdatedAt: c.UpdatedAt,
	}
}

func categoryOf(c *MemberCardCategory) *string {
	if c == nil {
		return nil
	}
	s := string(*c)
	return &s
}

func formatOf(f *MemberCardFormat) *string {
	if f == nil {
		return nil
	}
	s := string(*f)
	return &s
}

func (s *server) ListCards(ctx context.Context, _ ListCardsRequestObject) (ListCardsResponseObject, error) {
	cards, err := s.deps.Cards.List(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	items := make([]MemberCard, len(cards))
	for i, c := range cards {
		items[i] = toCardDTO(c)
	}
	return ListCards200JSONResponse{Body: MemberCardList{Items: items}}, nil
}

func (s *server) CreateCard(ctx context.Context, req CreateCardRequestObject) (CreateCardResponseObject, error) {
	b := req.Body
	c, err := s.deps.Cards.Create(ctx, userIDFrom(ctx), card.CreateInput{
		Name: b.Name, Number: b.CardNumber, Format: formatOf(b.CodeFormat), Color: b.Color, Category: categoryOf(b.Category), Note: b.Note,
	})
	if err != nil {
		return nil, err
	}
	return CreateCard201JSONResponse{Body: toCardDTO(c)}, nil
}

func (s *server) UpdateCard(ctx context.Context, req UpdateCardRequestObject) (UpdateCardResponseObject, error) {
	b := req.Body
	c, err := s.deps.Cards.Update(ctx, userIDFrom(ctx), req.Id, card.UpdateInput{
		Name: b.Name, Number: b.CardNumber, Format: formatOf(b.CodeFormat), Color: b.Color, Category: categoryOf(b.Category), Note: b.Note,
		IsFavorite: b.IsFavorite, SortOrder: b.SortOrder,
	})
	if err != nil {
		return nil, err
	}
	return UpdateCard200JSONResponse{Body: toCardDTO(c)}, nil
}

func (s *server) DeleteCard(ctx context.Context, req DeleteCardRequestObject) (DeleteCardResponseObject, error) {
	if err := s.deps.Cards.Delete(ctx, userIDFrom(ctx), req.Id); err != nil {
		return nil, err
	}
	return DeleteCard204Response{}, nil
}
