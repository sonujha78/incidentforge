import json
import logging
import os
from contextlib import asynccontextmanager

import pika
import redis
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

import metrics
from common import QUEUE, REDIS_URL, pool, rabbit_channel

log = logging.getLogger("api")
cache = redis.Redis.from_url(REDIS_URL, socket_timeout=0.5, socket_connect_timeout=0.5)


class Order(BaseModel):
    item: str = Field(min_length=1, max_length=100)
    quantity: int = Field(gt=0, le=1000)


@asynccontextmanager
async def lifespan(_: FastAPI):
    pool.open(wait=True)
    with pool.connection() as db:
        db.execute("""CREATE TABLE IF NOT EXISTS orders (
            id SERIAL PRIMARY KEY, item TEXT NOT NULL, quantity INT NOT NULL,
            status TEXT NOT NULL DEFAULT 'pending')""")
    yield
    pool.close()


app = FastAPI(title="IncidentForge Order API", lifespan=lifespan)
metrics.setup(app)


def insert_order(order: Order) -> int:
    with pool.connection() as db:
        return db.execute("INSERT INTO orders (item, quantity) VALUES (%s, %s) RETURNING id",
                          (order.item, order.quantity)).fetchone()[0]


def publish(order_id: int):
    conn, ch = rabbit_channel()
    try:
        ch.confirm_delivery()
        ch.basic_publish("", QUEUE, json.dumps({"id": order_id}),
                         pika.BasicProperties(delivery_mode=2))
    finally:
        conn.close()


@app.get("/health")
def health():
    return {"status": "ok", "version": os.getenv("APP_VERSION", "dev")}


@app.get("/ready")
def ready():
    try:
        with pool.connection() as db:
            db.execute("SELECT 1")
    except Exception:
        log.exception("database not ready")
        raise HTTPException(503, "database unavailable")
    return {"status": "ready"}


@app.post("/orders", status_code=201)
def create_order(order: Order):
    if os.getenv("FAIL_ORDERS") == "1":
        raise HTTPException(500, "simulated bad release")
    order_id = insert_order(order)
    publish(order_id)
    return {"id": order_id, "status": "pending"}


@app.get("/orders/{order_id}")
def get_order(order_id: int):
    key = f"order:{order_id}"
    try:
        if hit := cache.get(key):
            return json.loads(hit)
    except redis.RedisError:
        log.warning("cache read failed")
    with pool.connection() as db:
        row = db.execute("SELECT id, item, quantity, status FROM orders WHERE id = %s",
                         (order_id,)).fetchone()
    if not row:
        raise HTTPException(404, "order not found")
    data = dict(zip(("id", "item", "quantity", "status"), row))
    if data["status"] == "processed":
        try:
            cache.setex(key, 60, json.dumps(data))
        except redis.RedisError:
            log.warning("cache write failed")
    return data
