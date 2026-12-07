package mail

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"time"
)

type file struct{ dir string }

// NewFile writes each message to <dir>/<unix-nanos>.eml for local development.
func NewFile(dir string) Mailer { return file{dir: dir} }

func (f file) Send(_ context.Context, m Message) error {
	if err := os.MkdirAll(f.dir, 0o700); err != nil {
		return fmt.Errorf("mail: create dir: %w", err)
	}
	name := filepath.Join(f.dir, fmt.Sprintf("%d.eml", time.Now().UnixNano()))
	data := fmt.Sprintf("To: %s\nSubject: %s\n\n%s\n", m.To, m.Subject, m.Text)
	if err := os.WriteFile(name, []byte(data), 0o600); err != nil {
		return fmt.Errorf("mail: write file: %w", err)
	}
	return nil
}
