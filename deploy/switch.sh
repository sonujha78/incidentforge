#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
NEXT=${1:?usage: switch.sh blue|green}
[ "$(docker inspect -f '{{.State.Health.Status}}' "incidentforge-api-$NEXT-1")" = healthy ]
echo "set \$upstream http://api-$NEXT:8000;" > nginx/color/active.conf
docker exec incidentforge-nginx-1 nginx -s reload
echo "live: $NEXT"
