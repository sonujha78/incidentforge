#!/usr/bin/env bash
set -euo pipefail
DIR="$HOME/incidentforge-backups"
FILE="$DIR/orders-$(date +%F-%H%M%S).sql.gz"
docker exec incidentforge-postgres-1 pg_dump -U app --clean --if-exists orders | gzip > "$FILE.tmp"
mv "$FILE.tmp" "$FILE"
find "$DIR" -name 'orders-*.sql.gz' -mtime +7 -delete
echo "backup written: $FILE"
