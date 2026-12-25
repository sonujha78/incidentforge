#!/usr/bin/env bash
set -euo pipefail
trap 'docker rm -f if-disk >/dev/null' EXIT
docker run -d --name if-disk --tmpfs /logs:size=50m --entrypoint sleep redis:7-alpine 300 >/dev/null
echo "== Trigger: unrotated log fills a 50 MB volume"
docker exec if-disk sh -c 'dd if=/dev/zero of=/logs/debug.log bs=1M count=60' || true
echo "== Diagnose"; docker exec if-disk sh -c 'df -h /logs; du -sh /logs/*'
echo "== Fix: truncate the log"; docker exec if-disk sh -c ': > /logs/debug.log; df -h /logs'
