# Accidental data deletion
## Runbook
1. Stop further writes if possible.
2. Pick the latest good backup in ~/incidentforge-backups.
3. Restore in one transaction (see run.sh), then compare row counts.
## Postmortem (simulated)
- Impact: 205 of 411 rows deleted.
- Resolution: all 411 rows restored in under 1 s.
- Limit: the backup was taken just before the delete. With the daily schedule, up to 24 h of data could be lost.
- Action items (open): more frequent backups or WAL archiving, off-machine copies, scheduled restore test.
