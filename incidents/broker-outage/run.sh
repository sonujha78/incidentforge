#!/usr/bin/env bash
set -euo pipefail
trap 'docker start incidentforge-rabbitmq-1' EXIT
docker stop incidentforge-rabbitmq-1
for _ in $(seq 150); do
  curl -s -o /dev/null -w '%{http_code} ' -X POST localhost:8080/orders \
    -H 'Content-Type: application/json' -d '{"item":"alert","quantity":1}'
  sleep 1
done
echo
