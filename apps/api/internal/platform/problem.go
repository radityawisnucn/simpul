package platform

import (
	"encoding/json"
	"net/http"

	"github.com/gin-gonic/gin"
)

type problem struct {
	Type      string `json:"type"`
	Title     string `json:"title"`
	Status    int    `json:"status"`
	Detail    string `json:"detail"`
	Code      string `json:"code"`
	RequestID string `json:"requestId"`
}

// WriteProblem writes an RFC 9457 problem+json body with a stable code (D-17).
func WriteProblem(c *gin.Context, status int, code, detail string) {
	body, _ := json.Marshal(problem{
		Type:      "about:blank",
		Title:     http.StatusText(status),
		Status:    status,
		Detail:    detail,
		Code:      code,
		RequestID: RequestIDFrom(c.Request.Context()),
	})
	c.Data(status, "application/problem+json", body)
}
