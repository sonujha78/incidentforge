#!/usr/bin/env bash
set -euo pipefail
trap 'docker rm -f if-leak >/dev/null' EXIT
echo "== Trigger: leaking process with a 128 MB limit"
docker run --name if-leak --memory 128m --memory-swap 128m python:3.14-slim python -u -c '
a = []
while True:
    a.append(b"x" * 10_000_000)
    print("held MB:", len(a) * 10)' || echo "exit code: $?"
echo "== Diagnose"; docker inspect if-leak --format 'OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}'
echo "== Fix: bound the buffer"
docker run --rm --memory 128m python:3.14-slim python -c '
from collections import deque
a = deque(maxlen=5)
for _ in range(100):
    a.append(b"x" * 10_000_000)
print("finished 100 rounds within the limit")'
