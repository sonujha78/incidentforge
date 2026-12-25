import json
import urllib.request

base = "http://127.0.0.1:8000"
req = urllib.request.Request(base + "/orders",
                             data=json.dumps({"item": "smoke-test", "quantity": 1}).encode(),
                             headers={"Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=5) as res:
    order_id = json.load(res)["id"]
urllib.request.urlopen(f"{base}/orders/{order_id}", timeout=5)
print("smoke test passed")
