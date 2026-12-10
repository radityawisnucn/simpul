package httpapi

import (
	"context"
	"errors"
)

// Stubs until the accounts handlers land; the strict interface needs them to compile.

func (s *server) ListAccounts(context.Context, ListAccountsRequestObject) (ListAccountsResponseObject, error) {
	return nil, errors.New("not implemented")
}

func (s *server) CreateAccount(context.Context, CreateAccountRequestObject) (CreateAccountResponseObject, error) {
	return nil, errors.New("not implemented")
}

func (s *server) GetAccount(context.Context, GetAccountRequestObject) (GetAccountResponseObject, error) {
	return nil, errors.New("not implemented")
}

func (s *server) UpdateAccount(context.Context, UpdateAccountRequestObject) (UpdateAccountResponseObject, error) {
	return nil, errors.New("not implemented")
}

func (s *server) ArchiveAccount(context.Context, ArchiveAccountRequestObject) (ArchiveAccountResponseObject, error) {
	return nil, errors.New("not implemented")
}
