#!/usr/bin/env bash
# Creates the GELF UDP input via the Graylog REST API (idempotent).
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a

API="http://127.0.0.1:9000/api"
AUTH="${GRAYLOG_ADMIN_USER:-admin}:${GRAYLOG_ADMIN_PASSWORD:-admin}"

echo "Waiting for Graylog API (first start can take 1-2 min)..."
for i in $(seq 1 90); do
  if curl -fsS -u "$AUTH" "$API/system/lbstatus" 2>/dev/null | grep -qi alive; then break; fi
  sleep 3
  [ "$i" = 90 ] && { echo "Graylog did not become ready"; exit 1; }
done

if curl -fsS -u "$AUTH" "$API/system/inputs" | grep -q '"GELF UDP demo"'; then
  echo "Input 'GELF UDP demo' already exists."
  exit 0
fi

curl -fsS -u "$AUTH" -X POST "$API/system/inputs" \
  -H 'Content-Type: application/json' -H 'X-Requested-By: demo' \
  -d '{
    "title": "GELF UDP demo",
    "type": "org.graylog2.inputs.gelf.udp.GELFUDPInput",
    "global": true,
    "configuration": {
      "bind_address": "0.0.0.0",
      "port": 12201,
      "recv_buffer_size": 262144,
      "decompress_size_limit": 8388608
    }
  }' >/dev/null
echo "Created input 'GELF UDP demo' on 12201/udp."
