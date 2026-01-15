from fastapi import FastAPI
from prometheus_client import Counter, generate_latest, CONTENT_TYPE_LATEST
from starlette.responses import Response

app = FastAPI()

# Prometheus metric
requests_total = Counter('fastapi_requests_total', 'Total requests')

@app.get("/")
def read_root():
    requests_total.inc()
    return {"message": "Hello from FastAPI"}

@app.get("/metrics")
def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
