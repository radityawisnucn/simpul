package httpapi

import (
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/gin-gonic/gin"
)

func TestValidationError_HidesGoErrorText(t *testing.T) {
	w := httptest.NewRecorder()
	c, _ := gin.CreateTestContext(w)
	c.Request = httptest.NewRequest(http.MethodPost, "/x", nil)

	validationError(slog.New(slog.NewJSONHandler(io.Discard, nil)))(c,
		errors.New("json: cannot unmarshal string into Go struct field Req.amount of type int64"))

	var p map[string]any
	if err := json.Unmarshal(w.Body.Bytes(), &p); err != nil {
		t.Fatal(err)
	}
	if w.Code != http.StatusBadRequest || p["code"] != "VALIDATION_FAILED" {
		t.Fatalf("%d %v", w.Code, p)
	}
	if d, _ := p["detail"].(string); strings.Contains(d, "Go struct") || strings.Contains(d, "json:") {
		t.Fatalf("detail leaks Go error text: %q", d)
	}
}
