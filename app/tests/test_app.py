from unittest.mock import MagicMock

from fastapi.testclient import TestClient

import main
import worker

client = TestClient(main.app)


def test_health():
    assert client.get("/health").status_code == 200


def test_create_order(monkeypatch):
    monkeypatch.setattr(main, "insert_order", lambda order: 7)
    publish = MagicMock()
    monkeypatch.setattr(main, "publish", publish)
    res = client.post("/orders", json={"item": "book", "quantity": 2})
    assert res.status_code == 201
    assert res.json() == {"id": 7, "status": "pending"}
    publish.assert_called_once_with(7)


def test_rejects_zero_quantity():
    assert client.post("/orders", json={"item": "book", "quantity": 0}).status_code == 422


def test_bad_message_goes_to_dlq():
    ch, method = MagicMock(), MagicMock()
    worker.handle(ch, method, None, b"not-json")
    ch.basic_nack.assert_called_once_with(method.delivery_tag, requeue=False)
