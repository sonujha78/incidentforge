#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
TAG=${1:?usage: deploy.sh <commit-sha>}
IMAGE=ghcr.io/sonujha78/incidentforge:$TAG
NEXT=green
grep -q green nginx/color/active.conf && NEXT=blue

set_env() { touch .env; sed -i "/^$1=/d" .env; echo "$1=$2" >> .env; }
docker pull "$IMAGE"
set_env "${NEXT^^}_IMAGE" "$IMAGE"
set_env "${NEXT^^}_VERSION" "$TAG"
docker compose up -d --no-deps --wait "api-$NEXT"
docker compose exec -T "api-$NEXT" python - < smoke.py || { docker compose stop "api-$NEXT"; echo "deploy failed, traffic unchanged"; exit 1; }
./switch.sh "$NEXT"
