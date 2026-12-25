import time

from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from starlette.responses import Response

REQUESTS = Counter("http_requests_total", "HTTP requests", ["path", "status"])
LATENCY = Histogram("http_request_duration_seconds", "Request latency", ["path"],
                    buckets=(0.05, 0.1, 0.2, 0.3, 0.5, 1, 2, 5))


def setup(app):
    @app.middleware("http")
    async def observe(request, call_next):
        start, status = time.perf_counter(), 500
        try:
            response = await call_next(request)
            status = response.status_code
            return response
        finally:
            path = getattr(request.scope.get("route"), "path", "unmatched")
            REQUESTS.labels(path, status).inc()
            LATENCY.labels(path).observe(time.perf_counter() - start)

    @app.get("/metrics")
    def export():
        return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
