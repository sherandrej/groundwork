import threading
import unittest
import urllib.error
import urllib.request
from http.server import ThreadingHTTPServer

import app


class AppTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), app.Handler)
        cls.url = f"http://127.0.0.1:{cls.server.server_port}"
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def call(self, path, method="GET"):
        request = urllib.request.Request(self.url + path, method=method)
        try:
            with urllib.request.urlopen(request) as response:
                return response.status, response.read().decode()
        except urllib.error.HTTPError as error:
            with error:
                return error.code, error.read().decode()

    def test_health(self):
        self.assertEqual(self.call("/healthz")[0], 200)

    def test_success_and_failure_are_counted(self):
        app.Handler.failure_rate = 0.0
        self.assertEqual(self.call("/payments/card", "POST")[0], 201)
        app.Handler.failure_rate = 1.0
        self.assertEqual(self.call("/payments/card", "POST")[0], 402)
        metrics = self.call("/metrics")[1]
        self.assertIn('payments_total{provider="card",status="succeeded"} 1.0', metrics)
        self.assertIn('payments_total{provider="card",status="failed"} 1.0', metrics)

    def test_unknown_provider(self):
        self.assertEqual(self.call("/payments/cash", "POST")[0], 404)


if __name__ == "__main__":
    unittest.main()
