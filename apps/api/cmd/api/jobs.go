package main

import (
	"context"
	"errors"
	"log/slog"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

// job is a background task that run starts with platform.Every.
type job struct {
	name     string
	interval time.Duration
	run      func(context.Context) error
}

// maintenanceJobs lists the housekeeping of spec 8.6 and the daily reconciliation of FR-SYS-06.
func maintenanceJobs(pool *pgxpool.Pool, authSvc *auth.Service, demoSvc *demo.Service, ledgerSvc *ledger.Service, log *slog.Logger) []job {
	return []job{
		{"demo-purge", purgeInterval, func(ctx context.Context) error {
			n, err := demoSvc.PurgeExpired(ctx)
			if err == nil {
				log.Info("demo purge", "deleted", n)
			}
			return err
		}},
		{"idempotency-purge", purgeInterval, func(ctx context.Context) error {
			n, err := idempotency.Purge(ctx, pool)
			if err == nil {
				log.Info("idempotency purge", "deleted", n)
			}
			return err
		}},
		{"otp-purge", purgeInterval, func(ctx context.Context) error {
			n, err := authSvc.PurgeResetOTPs(ctx)
			if err == nil {
				log.Info("otp purge", "deleted", n)
			}
			return err
		}},
		{"retention-purge", dailyInterval, func(ctx context.Context) error {
			tokens, errTokens := authSvc.PurgeRefreshTokens(ctx)
			audit, errAudit := authSvc.PurgeAudit(ctx)
			log.Info("retention purge", "refreshTokens", tokens, "audit", audit)
			return errors.Join(errTokens, errAudit)
		}},
		{"reconcile", dailyInterval, func(ctx context.Context) error {
			_, err := ledgerSvc.Reconcile(ctx)
			return err
		}},
	}
}
