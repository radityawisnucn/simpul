package mail

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
)

const resendBaseURL = "https://api.resend.com"

type resend struct {
	apiKey, from, baseURL string
	client                *http.Client
}

// NewResend posts to the Resend HTTP API. The caller's client carries the request timeout.
func NewResend(apiKey, from string, client *http.Client) Mailer {
	return newResend(apiKey, from, resendBaseURL, client)
}

func newResend(apiKey, from, baseURL string, client *http.Client) Mailer {
	return &resend{apiKey: apiKey, from: from, baseURL: baseURL, client: client}
}

func (r *resend) Send(ctx context.Context, m Message) error {
	body, err := json.Marshal(map[string]any{"from": r.from, "to": []string{m.To}, "subject": m.Subject, "text": m.Text})
	if err != nil {
		return fmt.Errorf("mail: encode: %w", err)
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, r.baseURL+"/emails", bytes.NewReader(body))
	if err != nil {
		return fmt.Errorf("mail: build request: %w", err)
	}
	req.Header.Set("Authorization", "Bearer "+r.apiKey)
	req.Header.Set("Content-Type", "application/json")
	resp, err := r.client.Do(req)
	if err != nil {
		// *url.Error repeats the URL, which holds no recipient; the body is never part of it.
		return fmt.Errorf("mail: resend request failed: %w", err)
	}
	defer func() { _ = resp.Body.Close() }()
	if resp.StatusCode < 200 || resp.StatusCode > 299 {
		return fmt.Errorf("mail: resend answered %d", resp.StatusCode)
	}
	return nil
}
