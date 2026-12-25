# Bad deployment causing 5xx errors
## Runbook
1. Detect: deploy smoke test fails, or HighErrorRate fires after a release.
2. If the bad version is live: `make rollback`, then check `/health`.
3. If the deploy failed: traffic is unchanged. Read the smoke test error and the new color's logs.
## Postmortem (simulated)
- Impact: none. An order placed right after the failed deploy succeeded.
- Cause: release started with FAIL_ORDERS=1, so POST /orders returned 500.
- Detection: smoke test, before traffic switched.
- Resolution: the new color was stopped automatically.
- Found on review: the failed container was left running, so a rollback could have sent traffic to it. Fixed in deploy.sh.
