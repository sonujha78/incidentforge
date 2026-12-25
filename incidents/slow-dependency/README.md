# Slow dependency
## Runbook
1. Compare latency with the dependency's traces and logs.
2. Confirm client timeouts are set.
## Postmortem (simulated with Toxiproxy, separate API container)
- Impact: with 2 s latency on Redis, responses went from about 17 ms to about 1.04 s, all 200.
- Why: cache read and cache write each gave up at the 0.5 s timeout.
- Action items (open): circuit breaker to skip a slow cache.
