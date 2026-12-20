package platform

import "github.com/gin-gonic/gin"

// SecureHeaders sets the response headers of spec 11.4 that hold for every response. hsts is
// false for local plain http, where the header would be ignored anyway. Cache-Control: no-store
// is set per authenticated route by the API, not here.
func SecureHeaders(hsts bool) gin.HandlerFunc {
	return func(c *gin.Context) {
		h := c.Writer.Header()
		h.Set("X-Content-Type-Options", "nosniff")
		h.Set("Referrer-Policy", "no-referrer")
		if hsts {
			h.Set("Strict-Transport-Security", "max-age=31536000; includeSubDomains")
		}
		c.Next()
	}
}
