package platform

import (
	"net/http"
	"strings"

	"github.com/gin-gonic/gin"
)

// CORS allows the app origin (APP_ORIGIN) and, only when allowLocal is set (APP_ENV=local),
// http://localhost on any port (spec 11.4). The matched origin is echoed, never a wildcard,
// and every other origin gets no CORS headers.
func CORS(origin string, allowLocal bool) gin.HandlerFunc {
	return func(c *gin.Context) {
		// Vary on every response, so caches never reuse a response across origins.
		c.Writer.Header().Add("Vary", "Origin")
		if o := c.GetHeader("Origin"); o != origin && (!allowLocal || !isLocalhostOrigin(o)) {
			c.Next()
			return
		}
		h := c.Writer.Header()
		h.Set("Access-Control-Allow-Origin", c.GetHeader("Origin"))
		h.Set("Access-Control-Allow-Credentials", "true")
		h.Set("Access-Control-Expose-Headers", RequestIDHeader)
		if c.Request.Method == http.MethodOptions {
			h.Set("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS")
			h.Set("Access-Control-Allow-Headers", "Authorization, Content-Type, Idempotency-Key, X-Request-Id, X-Client, X-Requested-With")
			h.Set("Access-Control-Max-Age", "600")
			c.AbortWithStatus(http.StatusNoContent)
			return
		}
		c.Next()
	}
}

// isLocalhostOrigin matches http://localhost:<port> exactly, so lookalikes such as
// http://localhost.evil.com or an origin with user info never pass.
func isLocalhostOrigin(o string) bool {
	port, ok := strings.CutPrefix(o, "http://localhost:")
	if !ok || port == "" || len(port) > 5 {
		return false
	}
	for _, r := range port {
		if r < '0' || r > '9' {
			return false
		}
	}
	return true
}
