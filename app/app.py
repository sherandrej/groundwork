"""Demo payment service: enough behaviour to make transaction alerting real."""

import json
import os
import random
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

PAYMENTS = Counter("payments_total", "Processed payments", ["provider", "status"])
DURATION = Histogram("payment_duration_seconds", "Payment processing time", ["provider"])
PROVIDERS = ("card", "bank_transfer")

# Create every series up front, so a rate over "failed" is 0 and not "no data".
for _provider in PROVIDERS:
    for _status in ("succeeded", "failed"):
        PAYMENTS.labels(_provider, _status)


def process(provider: str, failure_rate: float) -> str:
    """Process one payment and record its outcome."""
    with DURATION.labels(provider).time():
        time.sleep(random.uniform(0.005, 0.05))
        status = "failed" if random.random() < failure_rate else "succeeded"
    PAYMENTS.labels(provider, status).inc()
    return status


class Handler(BaseHTTPRequestHandler):
    failure_rate = 0.0

    def _reply(self, code: int, body: bytes, content_type: str = "application/json") -> None:
        self.send_response(code)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path == "/healthz":
            self._reply(200, b'{"status":"ok"}')
        elif self.path == "/metrics":
            self._reply(200, generate_latest(), CONTENT_TYPE_LATEST)
        else:
            self._reply(404, b'{"error":"not found"}')

    def do_POST(self) -> None:
        provider = self.path.removeprefix("/payments/")
        if provider not in PROVIDERS:
            self._reply(404, b'{"error":"unknown provider"}')
            return
        status = process(provider, self.failure_rate)
        self._reply(201 if status == "succeeded" else 402, json.dumps({"status": status}).encode())

    def log_message(self, *args) -> None:
        """Metrics cover the traffic; skip a log line per probe."""


def simulate(rps: float, failure_rate: float) -> None:
    while True:
        process(random.choice(PROVIDERS), failure_rate)
        time.sleep(1 / rps)


def main() -> None:
    failure_rate = float(os.getenv("FAILURE_RATE", "0.01"))
    rps = float(os.getenv("SIMULATE_RPS", "5"))
    Handler.failure_rate = failure_rate
    if rps > 0:
        threading.Thread(target=simulate, args=(rps, failure_rate), daemon=True).start()
    ThreadingHTTPServer(("", 8080), Handler).serve_forever()


if __name__ == "__main__":
    main()
