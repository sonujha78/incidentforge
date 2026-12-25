# Redis outage
## Runbook
1. Check the Redis container and API warnings about cache reads.
2. Restart Redis and confirm database load returns to normal.
## Postmortem (simulated)
- Impact: none visible. Requests stayed 200, served from the database (16-21 ms).
- Why: cache errors are caught and the API falls back to PostgreSQL.
- Limit: not tested under load, so cache stampede is unverified.
