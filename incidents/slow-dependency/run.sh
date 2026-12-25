#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
trap 'docker rm -f if-slow-api if-toxi >/dev/null 2>&1' EXIT
LIVE=blue; grep -q green deploy/nginx/color/active.conf && LIVE=green
docker run -d --name if-toxi --network incidentforge-net ghcr.io/shopify/toxiproxy:2.12.0 >/dev/null
sleep 2
docker exec if-toxi /toxiproxy-cli create -l 0.0.0.0:6379 -u redis:6379 redis
sops exec-env deploy/secrets.enc.env "docker compose -f deploy/compose.yml run -d --no-deps --name if-slow-api -e REDIS_URL=redis://if-toxi:6379/0 api-$LIVE" >/dev/null
sleep 12
ID=$(docker exec incidentforge-postgres-1 psql -U app -d orders -tAc "SELECT max(id) FROM orders WHERE status='processed';")
get() { docker exec if-slow-api python -c "
import time, urllib.request
t = time.time()
code = urllib.request.urlopen('http://127.0.0.1:8000/orders/$ID', timeout=10).status
print(code, round(time.time() - t, 3), 's')"; }
echo "== Before"; get; get
echo "== Trigger: 2 s latency on Redis"
docker exec if-toxi /toxiproxy-cli toxic add -t latency -a latency=2000 redis
get; get
echo "== Fix: latency removed"
docker exec if-toxi /toxiproxy-cli toxic remove -n latency_downstream redis
get; get
