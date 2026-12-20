package main

import (
	"bytes"
	"context"
	"log/slog"
	"sort"
	"strings"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/config"
	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func jobsFixture(t *testing.T) ([]job, *bytes.Buffer) {
	t.Helper()
	pool := testdb.New(t)
	var buf bytes.Buffer
	log := slog.New(slog.NewJSONHandler(&buf, nil))
	authSvc := auth.NewService(pool, auth.NewTokens([]byte("test-secret-test-secret-test-secret"), time.Now), time.Now)
	return maintenanceJobs(pool, authSvc, demo.NewService(pool, authSvc, time.Now), ledger.NewService(pool, time.Now).WithLogger(log), log), &buf
}

// Spec 8.6 and FR-SYS-06: which job runs how often.
func TestMaintenanceJobs_NamesAndIntervals(t *testing.T) {
	jobs, _ := jobsFixture(t)
	got := map[string]time.Duration{}
	for _, j := range jobs {
		got[j.name] = j.interval
	}
	want := map[string]time.Duration{
		"demo-purge": purgeInterval, "idempotency-purge": purgeInterval, "otp-purge": purgeInterval,
		"retention-purge": dailyInterval, "reconcile": dailyInterval,
	}
	if len(got) != len(want) {
		t.Fatalf("jobs = %v, want %v", got, want)
	}
	for name, every := range want {
		if got[name] != every {
			t.Errorf("job %q every %v, want %v (jobs: %v)", name, got[name], every, sortedNames(got))
		}
	}
}

func sortedNames(m map[string]time.Duration) []string {
	var names []string
	for n := range m {
		names = append(names, n)
	}
	sort.Strings(names)
	return names
}

// Every job runs against a real database without error, and the reconcile job reports.
func TestMaintenanceJobs_RunCleanOnAnEmptyDatabase(t *testing.T) {
	jobs, buf := jobsFixture(t)
	for _, j := range jobs {
		if err := j.run(context.Background()); err != nil {
			t.Errorf("job %q: %v", j.name, err)
		}
	}
	if !strings.Contains(buf.String(), `"msg":"reconciliation clean"`) {
		t.Fatalf("the reconcile job did not run:\n%s", buf.String())
	}
}

// FR-SYS-03: the limits come from RATE_LIMITS; demo stays fixed at 10 per hour.
func TestAPILimiters_UseTheConfiguredLimits(t *testing.T) {
	now := time.Now()
	authL, userL, demoL := apiLimiters(config.Config{AuthPerMinute: 3, UserPerMinute: 5}, func() time.Time { return now })
	for name, c := range map[string]struct {
		allow func() bool
		limit int
	}{
		"auth": {func() bool { ok, _ := authL.Allow("k"); return ok }, 3},
		"user": {func() bool { ok, _ := userL.Allow("k"); return ok }, 5},
		"demo": {func() bool { ok, _ := demoL.Allow("k"); return ok }, 10},
	} {
		for i := 1; i <= c.limit; i++ {
			if !c.allow() {
				t.Fatalf("%s: call %d refused, limit is %d", name, i, c.limit)
			}
		}
		if c.allow() {
			t.Errorf("%s: call %d allowed, limit is %d", name, c.limit+1, c.limit)
		}
	}
}
