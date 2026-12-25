import os

import pika
from psycopg_pool import ConnectionPool

DB_URL = os.getenv("DATABASE_URL", "postgresql://app:app@127.0.0.1:15432/orders")
REDIS_URL = os.getenv("REDIS_URL", "redis://127.0.0.1:16379/0")
AMQP_URL = os.getenv("AMQP_URL", "amqp://guest:guest@127.0.0.1:15673/")
QUEUE = "orders"
DLQ = "orders.dead"

pool = ConnectionPool(DB_URL, min_size=1, max_size=int(os.getenv("DB_POOL_MAX", "10")),
                      timeout=3, open=False)


def rabbit_channel():
    conn = pika.BlockingConnection(pika.URLParameters(AMQP_URL))
    ch = conn.channel()
    ch.queue_declare(DLQ, durable=True)
    ch.queue_declare(QUEUE, durable=True, arguments={
        "x-dead-letter-exchange": "", "x-dead-letter-routing-key": DLQ})
    return conn, ch
