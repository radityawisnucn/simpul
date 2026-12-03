package platform

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

// CORS allows exactly one browser origin, the app (APP_ORIGIN). Other origins get no CORS headers.
func CORS(origin string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// Vary on every response, so caches never reuse a response across origins.
		c.Writer.Header().Add("Vary", "Origin")
		if c.GetHeader("Origin") != origin {
			c.Next()
			return
		}
		h := c.Writer.Header()
		h.Set("Access-Control-Allow-Origin", origin)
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
