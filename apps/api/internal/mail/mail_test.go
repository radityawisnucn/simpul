package mail

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestResend_SendsBearerAndJSONToTheEndpoint(t *testing.T) {
	var gotAuth, gotPath, gotMethod string
	var got map[string]any
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		gotAuth, gotPath, gotMethod = r.Header.Get("Authorization"), r.URL.Path, r.Method
		_ = json.NewDecoder(r.Body).Decode(&got)
		w.WriteHeader(http.StatusOK)
	}))
	defer srv.Close()

	m := newResend("k", "Simpul <no-reply@simpul.test>", srv.URL, srv.Client())
	err := m.Send(context.Background(), Message{To: "a@b.test", Subject: "Kode", Text: "123456"})
	if err != nil {
		t.Fatal(err)
	}
	if gotMethod != http.MethodPost || gotPath != "/emails" || gotAuth != "Bearer k" {
		t.Fatalf("method=%s path=%s auth=%s", gotMethod, gotPath, gotAuth)
	}
	to, _ := got["to"].([]any)
	if got["from"] != "Simpul <no-reply@simpul.test>" || len(to) != 1 || to[0] != "a@b.test" ||
		got["subject"] != "Kode" || got["text"] != "123456" {
		t.Fatalf("body = %v", got)
	}
}

func TestResend_NonSuccessIsAnErrorWithoutTheRecipient(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		http.Error(w, "bad", http.StatusUnprocessableEntity)
	}))
	defer srv.Close()

	err := newResend("k", "f@x.test", srv.URL, srv.Client()).
		Send(context.Background(), Message{To: "secret@person.test", Subject: "s", Text: "t"})
	if err == nil {
		t.Fatal("want error")
	}
	if strings.Contains(err.Error(), "secret@person.test") || !strings.Contains(err.Error(), "422") {
		t.Fatalf("error = %q", err)
	}
}

func TestResend_TransportErrorHasNoRecipient(t *testing.T) {
	srv := httptest.NewServer(http.NotFoundHandler())
	url := srv.URL
	srv.Close()
	err := newResend("k", "f@x.test", url, http.DefaultClient).
		Send(context.Background(), Message{To: "secret@person.test", Subject: "s", Text: "t"})
	if err == nil || strings.Contains(err.Error(), "secret@person.test") {
		t.Fatalf("error = %v", err)
	}
}

func TestFile_WritesOneEmlWithToSubjectAndBody(t *testing.T) {
	dir := filepath.Join(t.TempDir(), "mail")
	if err := NewFile(dir).Send(context.Background(), Message{To: "a@b.test", Subject: "Kode", Text: "123456"}); err != nil {
		t.Fatal(err)
	}
	files, _ := filepath.Glob(filepath.Join(dir, "*.eml"))
	if len(files) != 1 {
		t.Fatalf("files = %v", files)
	}
	b, _ := os.ReadFile(files[0])
	if string(b) != "To: a@b.test\nSubject: Kode\n\n123456\n" {
		t.Fatalf("content = %q", b)
	}
	di, _ := os.Stat(dir)
	fi, _ := os.Stat(files[0])
	if di.Mode().Perm() != 0o700 || fi.Mode().Perm() != 0o600 {
		t.Fatalf("modes dir=%v file=%v", di.Mode().Perm(), fi.Mode().Perm())
	}
}
