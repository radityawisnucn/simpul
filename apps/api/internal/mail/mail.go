// Package mail sends transactional email (ADR-0016). Implementations never log message content.
package mail

import "context"

type Message struct{ To, Subject, Text string }

type Mailer interface {
	Send(ctx context.Context, m Message) error
}
