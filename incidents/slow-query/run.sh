#!/usr/bin/env bash
set -euo pipefail
db() { docker exec incidentforge-postgres-1 psql -U app -d orders "$@"; }
Q="EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE item = 'needle';"

echo "== Trigger: large table with no index"
db -c "DROP INDEX IF EXISTS idx_orders_item;"
db -c "INSERT INTO orders (item, quantity, status) SELECT 'bulk-' || g, 1, 'processed' FROM generate_series(1,1000000) g;"
db -c "INSERT INTO orders (item, quantity, status) VALUES ('needle', 1, 'processed');"
db -c "ANALYZE orders;"
echo "== Diagnose"; db -c "$Q"
read -rp "Take a screenshot, then press Enter to fix..."
echo "== Fix: add the index without blocking writes"
db -c "CREATE INDEX CONCURRENTLY idx_orders_item ON orders (item);"
db -c "$Q"
read -rp "Take a screenshot, then press Enter to clean up..."
db -c "DELETE FROM orders WHERE item LIKE 'bulk-%' OR item = 'needle';"
db -c "VACUUM ANALYZE orders;"
