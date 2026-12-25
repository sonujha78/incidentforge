#!/usr/bin/env bash
set -euo pipefail
db() { docker exec -i incidentforge-postgres-1 psql -U app -d orders "$@"; }
count() { db -tAc "SELECT count(*) FROM orders;"; }

"$HOME/incidentforge-backups/backup.sh"
FILE=$(ls -t "$HOME"/incidentforge-backups/orders-*.sql.gz | head -1)
echo "rows before: $(count)"
echo "== Trigger: accidental delete"
db -c "DELETE FROM orders WHERE id % 2 = 0;"
echo "rows after delete: $(count)"
read -rp "Take a screenshot, then press Enter to restore..."
SECONDS=0
gunzip -c "$FILE" | db -q -v ON_ERROR_STOP=1 --single-transaction > /dev/null
echo "rows after restore: $(count), restore took ${SECONDS}s"
