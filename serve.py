#!/usr/bin/env python3
"""Local demo server — serves the mock Seller Central UI at /home."""

from http.server import HTTPServer, SimpleHTTPRequestHandler
import os

ROOT = os.path.dirname(os.path.abspath(__file__))
PORT = 8080
DEMO_HOST = "locasellercentral.amazon.co.uk"


class DemoHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def do_GET(self):
        raw = self.path
        path = raw.split("?", 1)[0]
        qs = ("?" + raw.split("?", 1)[1]) if "?" in raw else ""

        if path in ("/", "/index.html"):
            self.send_response(302)
            self.send_header("Location", "/home")
            self.end_headers()
            return

        if path in ("/home", "/home/"):
            self.path = "/index.html" + qs

        return super().do_GET()

    def log_message(self, fmt, *args):
        print(f"[{self.log_date_time_string()}] {args[0]}")


if __name__ == "__main__":
    os.chdir(ROOT)
    server = HTTPServer(("", PORT), DemoHandler)
    print(f"Seller Central demo: http://{DEMO_HOST}:{PORT}/home")
    print("Press Ctrl+C to stop.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")
