#!/usr/bin/env bash
set -euo pipefail
trap 'docker start incidentforge-redis-1 >/dev/null' EXIT
ID=$(docker exec incidentforge-postgres-1 psql -U app -d orders -tAc "SELECT max(id) FROM orders WHERE status='processed';")
get() { curl -s -o /dev/null -w '%{http_code} %{time_total}s\n' "localhost:8080/orders/$ID"; }
echo "== Before"; get; get
echo "== Trigger: Redis stopped"; docker stop incidentforge-redis-1 >/dev/null; get; get; get
echo "== Fix: Redis started"; docker start incidentforge-redis-1 >/dev/null; sleep 5; get; get
