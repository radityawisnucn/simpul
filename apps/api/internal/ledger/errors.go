package ledger

import "errors"

var (
	ErrNotFound           = errors.New("account or envelope not found")
	ErrArchived           = errors.New("account or envelope archived")
	ErrInsufficientFunds  = errors.New("account balance would go below zero")
	ErrEnvelopeNotAllowed = errors.New("tracking account takes no envelope")
	ErrAccountHasPockets  = errors.New("wallet has active pockets; post to a pocket")
	ErrLimitReached       = errors.New("journal limit reached")
)
