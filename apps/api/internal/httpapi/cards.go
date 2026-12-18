package httpapi

import (
	"context"
	"errors"
)

var errCardsPending = errors.New("cards: not implemented yet")

func (s *server) ListCards(context.Context, ListCardsRequestObject) (ListCardsResponseObject, error) {
	return nil, errCardsPending
}

func (s *server) CreateCard(context.Context, CreateCardRequestObject) (CreateCardResponseObject, error) {
	return nil, errCardsPending
}

func (s *server) UpdateCard(context.Context, UpdateCardRequestObject) (UpdateCardResponseObject, error) {
	return nil, errCardsPending
}

func (s *server) DeleteCard(context.Context, DeleteCardRequestObject) (DeleteCardResponseObject, error) {
	return nil, errCardsPending
}
