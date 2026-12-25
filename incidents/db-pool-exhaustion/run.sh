#!/usr/bin/env bash
set -euo pipefail
db() { docker exec incidentforge-postgres-1 psql -U app -d orders "$@"; }
codes=$(mktemp)

echo "== Trigger: a bad migration locks the orders table"
docker exec -d incidentforge-postgres-1 psql -U app -d orders -c "SET application_name='bad-migration'; BEGIN; LOCK TABLE orders; SELECT pg_sleep(300); COMMIT;"
sleep 2
seq 60 | xargs -P 30 -I{} curl -s -m 15 -o /dev/null -w '%{http_code}\n' -X POST localhost:8080/orders \
  -H 'Content-Type: application/json' -d '{"item":"pool","quantity":1}' > "$codes" &
sleep 5
echo "== Diagnose: who is blocking whom"
db -c "SELECT pid, application_name, wait_event_type, pg_blocking_pids(pid) AS blocked_by, left(query,40) AS query FROM pg_stat_activity WHERE datname='orders' AND state<>'idle' AND pid<>pg_backend_pid() ORDER BY pid LIMIT 15;"
wait || true
echo "== Impact (count, HTTP status)"; sort "$codes" | uniq -c
read -rp "Take a screenshot, then press Enter to fix..."
echo "== Fix: terminate the blocker"
db -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE application_name='bad-migration';"
sleep 5
curl -s -w ' HTTP %{http_code}\n' -X POST localhost:8080/orders -H 'Content-Type: application/json' -d '{"item":"recovered","quantity":1}'
