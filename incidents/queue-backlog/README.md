# Queue backlog
## Runbook
1. `rabbitmqctl list_queues name messages`, then check the worker.
2. Start or scale the worker and watch the queue drain. Check orders.dead.
## Postmortem (simulated)
- Impact: 200 orders waited unprocessed, none lost.
- Detection: QueueBacklog alert reached firing.
- Resolution: worker started, queue was 0 at the 20 s check, dead-letter queue 0.
- Action items (open): alert when there are no consumers.
