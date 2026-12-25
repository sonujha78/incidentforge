#!/usr/bin/env bash
set -euo pipefail
trap 'docker start incidentforge-worker-1 >/dev/null' EXIT
queues() { docker exec incidentforge-rabbitmq-1 rabbitmqctl -q list_queues name messages; }
echo "== Trigger: worker stopped, 200 orders arrive"
docker stop incidentforge-worker-1 >/dev/null
seq 200 | xargs -P 10 -I{} curl -s -o /dev/null -X POST localhost:8080/orders \
  -H 'Content-Type: application/json' -d '{"item":"backlog","quantity":1}'
queues
echo "== Waiting 170 s for the QueueBacklog alert"; sleep 170
curl -s localhost:9090/api/v1/query --data-urlencode 'query=ALERTS{alertname="QueueBacklog"}'; echo
echo "== Fix: start the worker"; docker start incidentforge-worker-1 >/dev/null
sleep 20; queues
