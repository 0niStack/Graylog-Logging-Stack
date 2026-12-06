"""Demo app: sends fake web-shop logs to Graylog as GELF over UDP (no deps)."""
import json, os, random, socket, time, zlib

HOST = os.getenv("GRAYLOG_HOST", "graylog")
PORT = int(os.getenv("GRAYLOG_PORT", "12201"))
RATE = float(os.getenv("APP_RATE", "2"))
ME = socket.gethostname()

sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

# GELF/syslog levels: 3=error 4=warning 6=info
SCENARIOS = [
    (60, 6, "GET /products 200", 200, "catalog"),
    (15, 6, "POST /cart 201 item added", 201, "cart"),
    (10, 6, "POST /checkout 200 order placed", 200, "checkout"),
    (6, 4, "GET /products/999 404 not found", 404, "catalog"),
    (4, 4, "POST /login 401 invalid credentials", 401, "auth"),
    (3, 3, "POST /checkout 500 payment gateway timeout", 500, "checkout"),
    (2, 3, "GET /health 503 database unavailable", 503, "catalog"),
]
USERS = ["sokha", "dara", "vanna", "chenda", "rithy", "bopha"]


def send(msg: dict):
    sock.sendto(zlib.compress(json.dumps(msg).encode()), (HOST, PORT))


while True:
    weights = [s[0] for s in SCENARIOS]
    _, level, text, status, service = random.choices(SCENARIOS, weights)[0]
    try:
        send({
            "version": "1.1",
            "host": ME,
            "short_message": text,
            "timestamp": time.time(),
            "level": level,
            "_service": service,
            "_http_status": status,
            "_user": random.choice(USERS),
            "_latency_ms": random.randint(20, 1800 if status >= 500 else 400),
            "_env": "demo",
        })
    except OSError:
        pass  # Graylog not resolvable yet
    time.sleep(1.0 / max(RATE, 0.1))
