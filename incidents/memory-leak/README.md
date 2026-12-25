# Container killed for running out of memory
## Runbook
1. `docker inspect` for OOMKilled and exit code 137.
2. Find the growing object, then bound it. Raising the limit only delays the kill.
## Postmortem (simulated, separate container)
- Impact: process killed between 120 MB and the next 10 MB allocation, 128 MB limit.
- Resolution: bounded buffer completed 100 rounds within the same limit.
- Action items (open): memory usage alert per container.
