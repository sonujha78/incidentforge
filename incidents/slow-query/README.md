# Slow query from a missing index
## Runbook
1. Run `EXPLAIN (ANALYZE, BUFFERS)` on the slow query.
2. Look for a sequential scan that discards most rows.
3. Fix: `CREATE INDEX CONCURRENTLY`, then compare the plan again.
## Postmortem (simulated)
- Setup: 1,000,000 extra rows, lookup by item (a diagnostic query, not an API endpoint).
- Before: parallel sequential scan, 23.057 ms, 7356 buffers.
- After: index scan, 0.093 ms, 4 buffers.
- Action items (open): review query plans for new queries, slow query logging.
