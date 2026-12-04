package auth

import (
	"bufio"
	"os"
	"strings"
	"testing"
)

func TestHashPassword_SpecParams(t *testing.T) {
	a, err := HashPassword("correct horse battery")
	if err != nil {
		t.Fatal(err)
	}
	b, _ := HashPassword("correct horse battery")
	if !strings.HasPrefix(a, "$argon2id$v=19$m=65536,t=3,p=2$") {
		t.Fatalf("unexpected prefix: %s", a)
	}
	if a == b {
		t.Fatal("hashes of the same password must differ (random salt)")
	}
}

func TestVerifyPassword(t *testing.T) {
	h, _ := HashPassword("correct horse battery")
	if ok, err := VerifyPassword(h, "correct horse battery"); err != nil || !ok {
		t.Fatalf("right password: ok=%v err=%v", ok, err)
	}
	if ok, err := VerifyPassword(h, "wrong horse battery"); err != nil || ok {
		t.Fatalf("wrong password: ok=%v err=%v", ok, err)
	}
	for _, bad := range []string{"", "plain", "$argon2id$v=19$m=65536,t=3,p=2$!!$!!", "$bcrypt$v=19$m=1,t=1,p=1$YQ$YQ"} {
		if _, err := VerifyPassword(bad, "x"); err == nil {
			t.Fatalf("malformed %q: want error", bad)
		}
	}
}

func commonSample(t *testing.T) string {
	t.Helper()
	f, err := os.Open("common_passwords.txt")
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = f.Close() }()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		if l := sc.Text(); l == "password123" {
			return l
		}
	}
	t.Fatal("password123 not in common list")
	return ""
}

func TestPasswordProblem(t *testing.T) {
	cases := []struct{ name, pw, want string }{
		{"9 runes", "ééééééééé", "TOO_SHORT"},
		{"10 runes", "éééééééééé", ""},
		{"common digits", "1234567890", "TOO_COMMON"},
		{"common with hash prefix", "#1babygirl", "TOO_COMMON"},
		{"common mixed case", "Password123", "TOO_COMMON"},
		{"129 runes", strings.Repeat("é", 129), "TOO_LONG"},
		{"128 runes", strings.Repeat("é", 128), ""},
	}
	commonSample(t)
	for _, c := range cases {
		if got := PasswordProblem(c.pw); got != c.want {
			t.Errorf("%s: got %q want %q", c.name, got, c.want)
		}
	}
}
