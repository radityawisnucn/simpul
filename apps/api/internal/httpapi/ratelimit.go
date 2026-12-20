package httpapi

import (
	"math"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

// authRateRoutes are the POST routes where a client can guess credentials or trigger mail.
// /auth/refresh and /auth/logout carry a high-entropy token and are session upkeep, /auth/demo
// has its own limit and /auth/password/change is a bearer route covered by the per-user limit.
var authRateRoutes = map[string]bool{
	basePath + "/auth/register":        true,
	basePath + "/auth/login":           true,
	basePath + "/auth/google":          true,
	basePath + "/auth/password/forgot": true,
	basePath + "/auth/password/reset":  true,
}

// refuse answers 429 RATE_LIMITED with the seconds until the caller's window ends.
func refuse(c *gin.Context, retryAfter time.Duration, detail string) {
	c.Header("Retry-After", strconv.Itoa(int(math.Ceil(retryAfter.Seconds()))))
	writeProblem(c, http.StatusTooManyRequests, "RATE_LIMITED", detail)
	c.Abort()
}

// demoRateLimit limits POST /auth/demo per client IP. A nil limiter disables it.
func demoRateLimit(l *platform.RateLimiter) MiddlewareFunc {
	return func(c *gin.Context) {
		if l == nil || c.Request.Method != http.MethodPost || c.FullPath() != basePath+"/auth/demo" {
			return
		}
		if ok, retryAfter := l.Allow(platform.LimitKey(c.ClientIP())); !ok {
			refuse(c, retryAfter, "too many demo starts, try again later")
		}
	}
}

// authRateLimit limits the credential routes per client IP (FR-SYS-03). A nil limiter disables it.
func authRateLimit(l *platform.RateLimiter) MiddlewareFunc {
	return func(c *gin.Context) {
		if l == nil || c.Request.Method != http.MethodPost || !authRateRoutes[c.FullPath()] {
			return
		}
		if ok, retryAfter := l.Allow(platform.LimitKey(c.ClientIP())); !ok {
			refuse(c, retryAfter, "too many attempts, try again later")
		}
	}
}

// userRateLimit limits every bearer route per user (FR-SYS-03). It must run after requireUser,
// so a request that failed authentication spends nobody's budget. A nil limiter disables it.
func userRateLimit(l *platform.RateLimiter) MiddlewareFunc {
	routes := bearerRoutes()
	return func(c *gin.Context) {
		if l == nil || !routes[c.Request.Method+" "+c.FullPath()] {
			return
		}
		if ok, retryAfter := l.Allow(userIDFrom(c).String()); !ok {
			refuse(c, retryAfter, "too many requests, slow down")
		}
	}
}
