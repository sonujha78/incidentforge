# Database connection pool exhaustion
## Runbook
1. Detect: 500 and 504 responses on POST /orders.
2. Find the blocker with `pg_blocking_pids()` on pg_stat_activity (see run.sh).
3. Fix: `pg_terminate_backend(<blocker pid>)`, after confirming it is safe to kill.
4. Verify: a new order returns 201.
## Postmortem (simulated)
- Impact: of 60 requests, 50 got 500 and 10 got 504.
- Cause: a migration held a lock on orders. All 10 pool connections waited on it.
- 500: no free connection within 3 s. 504: Nginx gave up after 10 s.
- The 10 requests that got 504 still saved orders once the lock cleared, so retries would duplicate them.
- Resolution: blocking session terminated, next order returned 201.
- Action items (open): lock_timeout for migrations, statement_timeout for the app, idempotency keys, pool wait alert.
