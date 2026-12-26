#!/usr/bin/env python3
"""Receive POSTed payloads from the headless browser and save them to disk."""
import http.server
import os
import sys

OUT_DIR = "/home/z/my-project/recovered/browser_dump"
os.makedirs(OUT_DIR, exist_ok=True)


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        # Route: /<filename>
        name = self.path.lstrip("/").replace("/", "_") or "payload.bin"
        # Keep only a safe basename
        name = os.path.basename(name)
        data = self.rfile.read(length)
        path = os.path.join(OUT_DIR, name)
        with open(path, "wb") as f:
            f.write(data)
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(b"OK " + str(len(data)).encode())
        print(f"saved {len(data)} bytes -> {path}", flush=True)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8899
    server = http.server.HTTPServer(("127.0.0.1", port), Handler)
    print(f"listening on 127.0.0.1:{port}", flush=True)
    server.serve_forever()
