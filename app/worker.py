import json
import logging

from common import QUEUE, pool, rabbit_channel

log = logging.getLogger("worker")


def handle(ch, method, _props, body):
    try:
        order_id = json.loads(body)["id"]
        with pool.connection() as db:
            db.execute("UPDATE orders SET status = 'processed' WHERE id = %s", (order_id,))
        ch.basic_ack(method.delivery_tag)
        log.info("processed order %s", order_id)
    except Exception:
        log.exception("failed, sending to dead-letter queue")
        ch.basic_nack(method.delivery_tag, requeue=False)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    logging.getLogger("pika").setLevel(logging.WARNING)
    pool.open(wait=True)
    _, channel = rabbit_channel()
    channel.basic_qos(prefetch_count=10)
    channel.basic_consume(QUEUE, handle)
    channel.start_consuming()
