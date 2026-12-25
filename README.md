# IncidentForge

A small order-processing system that I run like a production service: ship it through a pipeline, watch it, break it on purpose, and write down how each failure was found and fixed.

It is a practice project. All incidents are simulated on a single Ubuntu machine.

## Why I built it

Tutorials usually stop at deployment. Day-to-day operations start after that: alerts, rollbacks, locked tables, full disks and postmortems. I wanted hands-on practice with those.

## Architecture

```mermaid
flowchart LR
  U[Client] --> N[Nginx]
  N -->|live color| B[API blue]
  N -.->|standby| G[API green]
  B --> P[(PostgreSQL)]
  B --> R[(Redis)]
  B --> Q[[RabbitMQ]]
  Q --> W[Worker]
  W --> P
```

The API saves an order as `pending`, publishes a job, and the worker marks it `processed`. Both colors use the same database, cache and queue. Only the live color receives user traffic.

## Observability

```mermaid
flowchart LR
  A[API, worker] -->|traces| T[Tempo]
  C[Container logs] --> AL[Alloy] --> L[Loki]
  M[API, RabbitMQ, node exporter] -->|scraped| PR[Prometheus] --> AM[Alertmanager]
  T --> GF[Grafana]
  L --> GF
  PR --> GF
```

Alerts: ApiDown, HighErrorRate, HighLatency, QueueBacklog, DiskAlmostFull. Alertmanager has no notification channel configured yet.

## Delivery

```mermaid
flowchart TD
  PR[Pull request] --> C[Ruff, pytest, Gitleaks, Hadolint]
  C --> I[Build image, Trivy scan]
  I -->|merged to main| H[Push to GHCR]
  H -->|make deploy| S[Start idle color]
  S --> T{Smoke test passes?}
  T -->|yes| SW[Nginx switches traffic]
  T -->|no| X[Stop new color, traffic unchanged]
```

GitHub Actions and the scan tools are pinned by commit SHA or digest. Deployment is started by hand on the host. Blue-green covers the API only.

## Stack

Python, FastAPI, PostgreSQL, Redis, RabbitMQ, Nginx, Docker Compose, GitHub Actions, GHCR, Terraform, Ansible, SOPS with age, Prometheus, Alertmanager, Grafana, Loki, Alloy, Tempo, OpenTelemetry, Toxiproxy.

## Run it yourself

You need Docker with Compose, Terraform, Ansible, cron, SOPS, age, Make and Python 3.

The committed secrets are encrypted with my key, so create your own:

```bash
mkdir -p ~/.config/sops/age && age-keygen -o ~/.config/sops/age/keys.txt
sed -i "s/age: .*/age: $(age-keygen -y ~/.config/sops/age/keys.txt)/" .sops.yaml
for k in POSTGRES RABBITMQ GRAFANA; do echo "${k}_PASSWORD=$(openssl rand -hex 24)"; done |
  sops -e --input-type dotenv --output-type dotenv --filename-override deploy/secrets.enc.env /dev/stdin > /tmp/s &&
  mv /tmp/s deploy/secrets.enc.env
make infra
make up
curl -X POST localhost:8080/orders -H 'Content-Type: application/json' -d '{"item":"book","quantity":1}'
```

Grafana: `localhost:3000` (user `admin`). Prometheus: `localhost:9090`.

`make deploy TAG=<commit sha>` and `make rollback` handle releases. `deploy/deploy.sh` points at my image, so change it in a fork.

## Incident drills

Each folder in `incidents/` has a `run.sh` and a runbook with a short postmortem.

| Incident | What happened in my run |
| --- | --- |
| [Bad deployment](incidents/bad-deploy) | Smoke test failed, traffic never switched |
| [DB pool exhaustion](incidents/db-pool-exhaustion) | Table lock: 50 requests got 500, 10 got 504 |
| [Slow query](incidents/slow-query) | Index took a lookup from 23.057 ms to 0.093 ms |
| [Accidental delete](incidents/backup-restore) | 205 of 411 rows deleted, all restored |
| [RabbitMQ outage](incidents/broker-outage) | Alert fired, 390 orders left pending |
| [Queue backlog](incidents/queue-backlog) | 200 jobs queued, alert fired, drained |
| [Redis outage](incidents/cache-outage) | Reads stayed 200 using the database |
| [Slow dependency](incidents/slow-dependency) | 2 s Redis latency, replies about 1.04 s |
| [Disk full](incidents/disk-full) | 50 MB volume filled, log truncated |
| [Memory leak](incidents/memory-leak) | OOMKilled, exit code 137 |
| [TLS expiry](incidents/tls-expiry) | Expiry detected, certificate renewed |

The disk, memory and TLS drills run in separate throwaway containers.

## Screenshots

![Trace from API to worker](docs/images/trace.png)
![Worker logs in Loki](docs/images/logs.png)
![Error spikes during the RabbitMQ outage](docs/images/dashboard.png)
![Lock blocking inserts](docs/images/db-lock.png)
![Query plan before and after the index](docs/images/slow-query.png)

## Known gaps

- The API commits to the database before publishing, so a broker outage leaves orders pending. A transactional outbox would fix this.
- Retries can create duplicate orders: there are no idempotency keys.
- Backups are daily and stay on the same machine.
- The main stack serves plain HTTP on localhost.

## License

MIT
