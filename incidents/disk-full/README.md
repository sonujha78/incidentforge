# Disk filling up
## Runbook
1. `df -h` to find the full filesystem, then `du -sh` to find the file.
2. Truncate the active log (`: > file`) instead of deleting it, then add rotation.
## Postmortem (simulated, isolated 50 MB tmpfs)
- Impact: writes failed with "No space left on device" at 100% usage.
- Resolution: log truncated, usage back to 0%.
- Action items (open): log rotation, size limits for Docker logs.
