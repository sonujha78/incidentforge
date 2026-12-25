# RabbitMQ outage and dual write
## Runbook
1. Detect: HighErrorRate fires on /orders.
2. Check: `docker ps` and logs for rabbitmq.
3. Fix: `docker start incidentforge-rabbitmq-1`, confirm worker is consuming.
4. Count stuck orders: `SELECT status, count(*) FROM orders GROUP BY status;`
## Postmortem (simulated)
- Impact: 390 requests returned 500 over two test runs, and 390 orders stayed pending.
- Cause: broker stopped. The API commits to the database before publishing.
- Detection: HighErrorRate reached firing.
- Resolution: broker restarted. Stuck orders were not republished.
- Action items (open): transactional outbox, republish job, alert on broker down.
