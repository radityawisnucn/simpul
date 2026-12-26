package httpapi

import (
	"context"
	"net/http"

	"github.com/google/uuid"
	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

type AccountService interface {
	Create(ctx context.Context, userID uuid.UUID, in account.CreateInput) (account.Account, error)
	List(ctx context.Context, userID uuid.UUID, includeArchived bool) (account.List, error)
	Get(ctx context.Context, userID, id uuid.UUID) (account.Account, error)
	Update(ctx context.Context, userID, id uuid.UUID, in account.UpdateInput) (account.Account, error)
	Archive(ctx context.Context, userID, id uuid.UUID) error
}

func toMoney(m account.Money) Money {
	return Money{AmountMinor: m.AmountMinor, Currency: Currency(m.Currency)}
}

func toMoneys(ms []account.Money) []Money {
	out := make([]Money, len(ms))
	for i, m := range ms {
		out[i] = toMoney(m)
	}
	return out
}

func toAccountDTO(a account.Account) Account {
	out := Account{
		Id: a.ID, ParentAccountId: a.ParentID, Name: a.Name, Type: AccountType(a.Type),
		InstitutionCode: a.InstitutionCode, InstitutionName: a.InstitutionName,
		Currency: Currency(a.Currency), IsBudgeted: a.IsBudgeted, Balance: toMoney(a.Balance),
		Color: a.Color, CardDesign: a.CardDesign, SortOrder: a.SortOrder, IsArchived: a.IsArchived,
		Version: int(a.Version), CreatedAt: a.CreatedAt,
	}
	if a.Cells != nil {
		cells := make([]AccountCell, len(a.Cells))
		for i, c := range a.Cells {
			cells[i] = AccountCell{EnvelopeId: c.EnvelopeID, Balance: toMoney(c.Balance)}
		}
		out.Cells = &cells
	}
	if a.Pockets != nil {
		pockets := make([]Account, len(a.Pockets))
		for i, p := range a.Pockets {
			pockets[i] = toAccountDTO(p)
		}
		out.Pockets = &pockets
	}
	return out
}

func toAccountListDTO(l account.List) AccountList {
	groups := make([]AccountGroup, len(l.Groups))
	for i, g := range l.Groups {
		accounts := make([]Account, len(g.Accounts))
		for j, a := range g.Accounts {
			accounts[j] = toAccountDTO(a)
		}
		groups[i] = AccountGroup{
			InstitutionCode: g.InstitutionCode, InstitutionName: g.InstitutionName,
			Accounts: accounts, Subtotals: toMoneys(g.Subtotals),
		}
	}
	out := AccountList{Groups: groups, Totals: toMoneys(l.Totals)}
	if l.GrandTotal != nil {
		m := toMoney(*l.GrandTotal)
		out.GrandTotal = &m
	}
	if l.Fx != nil {
		out.Fx = &FxRef{Rate: l.Fx.Rate, RateDate: openapi_types.Date{Time: l.Fx.Date}, Stale: l.Fx.Stale}
	}
	return out
}

func (s *server) ListAccounts(ctx context.Context, req ListAccountsRequestObject) (ListAccountsResponseObject, error) {
	includeArchived := req.Params.IncludeArchived != nil && *req.Params.IncludeArchived
	l, err := s.deps.Accounts.List(ctx, userIDFrom(ctx), includeArchived)
	if err != nil {
		return nil, err
	}
	return ListAccounts200JSONResponse{Body: toAccountListDTO(l)}, nil
}

func (s *server) CreateAccount(ctx context.Context, req CreateAccountRequestObject) (CreateAccountResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/accounts", b)
	if err != nil {
		return nil, err
	}
	in := account.CreateInput{
		Name: b.Name, ParentID: b.ParentAccountId, InstitutionCode: b.InstitutionCode,
		IsBudgeted: b.IsBudgeted, Color: b.Color, Key: key,
	}
	if b.OpeningBalanceMinor != nil {
		in.OpeningBalanceMinor = *b.OpeningBalanceMinor
	}
	if b.Type != nil {
		in.Type = string(*b.Type)
	}
	if b.InstitutionName != nil {
		in.InstitutionName = *b.InstitutionName
	}
	if b.Currency != nil {
		in.Currency = string(*b.Currency)
	}
	a, err := s.deps.Accounts.Create(ctx, userIDFrom(ctx), in)
	if err != nil {
		return nil, err
	}
	return CreateAccount201JSONResponse{Body: toAccountDTO(a)}, nil
}

func (s *server) GetAccount(ctx context.Context, req GetAccountRequestObject) (GetAccountResponseObject, error) {
	a, err := s.deps.Accounts.Get(ctx, userIDFrom(ctx), req.Id)
	if err != nil {
		return nil, err
	}
	return GetAccount200JSONResponse{Body: toAccountDTO(a)}, nil
}

func (s *server) UpdateAccount(ctx context.Context, req UpdateAccountRequestObject) (UpdateAccountResponseObject, error) {
	b := req.Body
	if b.Version == nil { // the generated field is a pointer so absent and 0 differ
		return nil, &auth.ValidationError{Fields: []auth.FieldError{{Field: "version", Code: "REQUIRED"}}}
	}
	in := account.UpdateInput{
		Version: *b.Version, Name: b.Name, Color: b.Color,
		InstitutionCode: b.InstitutionCode, InstitutionName: b.InstitutionName, IsBudgeted: b.IsBudgeted,
		SortOrder: b.SortOrder, CardDesign: b.CardDesign,
	}
	a, err := s.deps.Accounts.Update(ctx, userIDFrom(ctx), req.Id, in)
	if err != nil {
		return nil, err
	}
	return UpdateAccount200JSONResponse{Body: toAccountDTO(a)}, nil
}

func (s *server) ArchiveAccount(ctx context.Context, req ArchiveAccountRequestObject) (ArchiveAccountResponseObject, error) {
	if err := s.deps.Accounts.Archive(ctx, userIDFrom(ctx), req.Id); err != nil {
		return nil, err
	}
	return ArchiveAccount204Response{}, nil
}
