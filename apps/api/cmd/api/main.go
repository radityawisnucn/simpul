// Command api runs the Simpul HTTP API.
package main

import (
	"context"
	"errors"
	"fmt"
	"math/rand/v2"
	"net/http"
	"os"
	"os/signal"
	"sync"
	"syscall"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/catalog"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/config"
	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/mail"
	"github.com/radityawisnucn/simpul/apps/api/internal/onboarding"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/report"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run() error {
	cfg, err := config.Load(os.Getenv)
	if err != nil {
		return err
	}
	cardCipher, err := card.NewCipher(cfg.CardEncKey)
	if err != nil {
		return err
	}
	log := platform.NewLogger(cfg.LogLevel)
	if cfg.AppEnv != "local" {
		gin.SetMode(gin.ReleaseMode)
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	pool, err := platform.OpenPool(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close() // runs after the server has shut down
	if err := platform.Migrate(ctx, pool); err != nil {
		return err
	}

	mailer := mail.NewFile("tmp/mail") // config only allows an empty key in local
	if cfg.ResendAPIKey != "" {
		mailer = mail.NewResend(cfg.ResendAPIKey, cfg.MailFrom, &http.Client{Timeout: 10 * time.Second})
	}

	tokens := auth.NewTokens(cfg.JWTSecret, time.Now)
	googleKeys := oidc.NewRemoteKeySet(ctx, googleCertsURL)
	authSvc := auth.NewService(pool, tokens, time.Now).WithGoogle(auth.NewGoogleVerifier(cfg.GoogleClientIDs, googleKeys)).
		WithMailer(mailer).WithLogger(log)
	demoSvc := demo.NewService(pool, authSvc, time.Now)

	jobCtx, stopJobs := context.WithCancel(ctx)
	var jobs sync.WaitGroup
	defer func() { // registered after pool.Close, so it runs first on every return path
		stopJobs()
		jobs.Wait()
	}()
	jitter := func() time.Duration { return rand.N(purgeJitter) } //nolint:gosec // G404: schedule jitter, not a secret
	jobs.Go(func() {
		platform.Every(jobCtx, purgeInterval, jitter, log, "demo-purge", func(ctx context.Context) error {
			n, err := demoSvc.PurgeExpired(ctx)
			if err == nil {
				log.Info("demo purge", "deleted", n)
			}
			return err
		})
	})
	jobs.Go(func() {
		platform.Every(jobCtx, purgeInterval, jitter, log, "idempotency-purge", func(ctx context.Context) error {
			n, err := idempotency.Purge(ctx, pool)
			if err == nil {
				log.Info("idempotency purge", "deleted", n)
			}
			return err
		})
	})

	jobs.Go(func() {
		platform.Every(jobCtx, purgeInterval, jitter, log, "otp-purge", func(ctx context.Context) error {
			n, err := authSvc.PurgeResetOTPs(ctx)
			if err == nil {
				log.Info("otp purge", "deleted", n)
			}
			return err
		})
	})
	jobs.Go(func() {
		platform.Every(jobCtx, dailyInterval, jitter, log, "retention-purge", func(ctx context.Context) error {
			tokens, errTokens := authSvc.PurgeRefreshTokens(ctx)
			audit, errAudit := authSvc.PurgeAudit(ctx)
			log.Info("retention purge", "refreshTokens", tokens, "audit", audit)
			return errors.Join(errTokens, errAudit)
		})
	})
	jobs.Go(func() {
		platform.Every(jobCtx, dailyInterval, jitter, log, "reconcile", func(ctx context.Context) error {
			return ledger.LogReconcile(ctx, pool, log)
		})
	})

	fxSvc := fx.NewService(pool, fx.NewClient(&http.Client{Timeout: fxTimeout}, fx.DefaultBaseURL), time.Now, log)
	jobs.Go(func() {
		syncRates, wait := fxSvc.Job()
		platform.Every(jobCtx, 0, wait, log, "fx-sync", syncRates)
	})

	ledgerSvc := ledger.NewService(pool, time.Now)
	// One assignment per line so two branches adding a service do not touch the same line.
	deps := httpapi.Deps{
		Logger: log, AppOrigin: cfg.AppOrigin, AllowLocalOrigins: cfg.AppEnv == "local", Ready: pool.Ping, CookieSecure: cfg.CookieSecure,
		AuthLimiter:    platform.NewRateLimiter(cfg.AuthPerMinute, time.Minute, time.Now),
		DemoLimiter:    platform.NewRateLimiter(demoStartsPerHour, time.Hour, time.Now),
		UserLimiter:    platform.NewRateLimiter(cfg.UserPerMinute, time.Minute, time.Now),
		TrustedProxies: cfg.TrustedProxyCIDRs, ClientIPHeader: cfg.ClientIPHeader,
	}
	accounts := account.NewService(pool)
	deps.Accounts = accounts
	deps.Auth = authSvc
	deps.Cards = card.NewService(pool, cardCipher)
	deps.Catalog = catalog.Source{}
	deps.Categories = category.NewService(pool)
	deps.Demo = demoSvc
	deps.Envelopes = envelope.NewService(pool, time.Now)
	deps.Fx = fxSvc
	deps.Journals = ledgerSvc
	deps.Onboarding = onboarding.NewService(pool)
	deps.Reconciler = ledgerSvc
	deps.Recurring = recurring.NewService(pool, ledgerSvc, time.Now)
	deps.Reports = report.NewService(pool, time.Now)
	deps.Tokens = tokens
	deps.Wealth = wealth.NewService(pool, accounts, time.Now)
	srv := newServer(cfg.HTTPAddr, httpapi.NewRouter(deps))
	errc := make(chan error, 1)
	go func() {
		log.Info("listening", "addr", cfg.HTTPAddr, "env", cfg.AppEnv)
		errc <- srv.ListenAndServe()
	}()

	select {
	case err := <-errc:
		return err
	case <-ctx.Done():
	}
	log.Info("shutting down")
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		return fmt.Errorf("shutdown: %w", err)
	}
	if err := <-errc; !errors.Is(err, http.ErrServerClosed) {
		return err
	}
	return nil
}

// demoStartsPerHour caps POST /auth/demo per client IP (FR-SYS-03).
const demoStartsPerHour = 10

// The purge gap stays at most one hour so demo data is gone within 25 h (NFR-PRIV-01).
const (
	purgeInterval = 55 * time.Minute
	purgeJitter   = 5 * time.Minute
)

// dailyInterval is the gap between runs of the daily jobs (spec 8.6 retention, FR-SYS-06 reconciliation);
// the first run is at startup.
const dailyInterval = 24 * time.Hour

// fxTimeout bounds each call to the rate provider, so a hung one cannot stall the sync job.
const fxTimeout = 15 * time.Second

const googleCertsURL = "https://www.googleapis.com/oauth2/v3/certs"

// maxBodyBytes caps request bodies; the largest planned payload (onboarding) is far below it.
const maxBodyBytes = 1 << 20

// newServer bounds every phase of a connection so slow clients cannot hold it open.
func newServer(addr string, h http.Handler) *http.Server {
	return &http.Server{
		Addr:              addr,
		Handler:           http.MaxBytesHandler(h, maxBodyBytes),
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		WriteTimeout:      30 * time.Second,
		IdleTimeout:       60 * time.Second,
	}
}
