from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os
from datetime import datetime, timezone


class CloudReceiver(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/health":
            self.send_response(404)
            self.end_headers()
            return

        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"status":"ok"}')

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(length)

        try:
            payload = json.loads(body.decode("utf-8"))
        except json.JSONDecodeError:
            self.send_response(400)
            self.end_headers()
            self.wfile.write(b"invalid json")
            return

        received_at = datetime.now(timezone.utc).isoformat(timespec="milliseconds")
        vehicle = payload.get("vehicle", {})
        ai = payload.get("ai", {})
        adas = payload.get("adas", {})

        print(
            json.dumps(
                {
                    "received_at": received_at,
                    "speed": vehicle.get("speed"),
                    "risk_level": ai.get("risk_level"),
                    "adas_decision": adas.get("decision"),
                    "driver_message": adas.get("driver_message"),
                },
                separators=(",", ":"),
            ),
            flush=True,
        )

        self.send_response(202)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"accepted":true}')

    def log_message(self, fmt, *args):
        return


def main():
    host = os.getenv("CLOUD_RECEIVER_HOST", "0.0.0.0")
    port = int(os.getenv("CLOUD_RECEIVER_PORT", "8080"))
    server = HTTPServer((host, port), CloudReceiver)
    print(f"cloud_receiver listening on {host}:{port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
