package httpapi

import (
	"math"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

// demoRateLimit limits POST /auth/demo per client IP. A nil limiter disables it.
func demoRateLimit(l *platform.RateLimiter) MiddlewareFunc {
	return func(c *gin.Context) {
		if l == nil || c.Request.Method != http.MethodPost || c.FullPath() != basePath+"/auth/demo" {
			return
		}
		if ok, retryAfter := l.Allow(platform.LimitKey(c.ClientIP())); !ok {
			c.Header("Retry-After", strconv.Itoa(int(math.Ceil(retryAfter.Seconds()))))
			writeProblem(c, http.StatusTooManyRequests, "RATE_LIMITED", "too many demo starts, try again later")
			c.Abort()
		}
	}
}
