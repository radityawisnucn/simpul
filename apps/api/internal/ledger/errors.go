package ledger

import "errors"

var (
	ErrNotFound           = errors.New("account or envelope not found")
	ErrJournalNotFound    = errors.New("journal not found")
	ErrArchived           = errors.New("account or envelope archived")
	ErrInsufficientFunds  = errors.New("account balance would go below zero")
	ErrEnvelopeNotAllowed = errors.New("tracking account takes no envelope")
	ErrAccountHasPockets  = errors.New("wallet has active pockets; post to a pocket")
	ErrLimitReached       = errors.New("journal limit reached")
	ErrInvalidAllocation  = errors.New("allocation line is invalid")

	ErrSameSourceAndTarget = errors.New("transfer source and target are the same")
	ErrCurrencyMismatch    = errors.New("transfer accounts have different currencies")
	ErrSameCurrency        = errors.New("fx transfer accounts have the same currency")

	ErrAlreadyReversed = errors.New("journal was reversed before")
	ErrNotReversible   = errors.New("journal cannot be reversed or amended")
)
