# Graylog Demo

Centralized log management demo: **Graylog 6.1 + MongoDB + OpenSearch**, with a tiny Python app that ships fake web-shop logs via **GELF UDP**.

```
demo-app --GELF/UDP 12201--> Graylog --> OpenSearch (messages)
                               |
                               +--> MongoDB (config)        UI: http://127.0.0.1:9000
```

## Requirements
- Docker + Compose **or** Podman + podman-compose
- ~3 GB free RAM
- Linux host: `sudo sysctl -w vm.max_map_count=262144`
  (persist: `echo 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-opensearch.conf`)

## Run
```bash
make all        # = make up + make setup
```
Wait ~1-2 minutes on first start. Login: **admin / admin** (change in `.env`).

`make setup` creates the *GELF UDP demo* input through the REST API. Without an input Graylog drops incoming logs.

## Explore in the UI
1. **Search** -> set range to *Last 5 minutes* -> you should see messages.
2. Try queries:
   - `level:3` (errors)
   - `http_status:>=500`
   - `service:checkout AND http_status:500`
   - `user:sokha AND NOT http_status:200`
3. Click a field in the sidebar -> **Show top values** / **Generate chart**.
4. **Dashboards -> Create** -> add widgets: count by `service`, top `user`, average `latency_ms`.
5. **Alerts -> Event Definitions -> Create**: filter `http_status:>=500`, condition *count > 5 in 1 minute*.
6. **Streams -> Create stream**: rule `level <= 4` -> an "Errors" stream.

## Handy commands
| Command | What |
|---|---|
| `make ps` | container status |
| `make logs` | follow logs |
| `make test` | send one manual GELF message |
| `make down` | stop (keep data) |
| `make clean` | stop and delete data |

## Send your own logs
- GELF: `127.0.0.1:12201` (UDP/TCP)
- Add a Syslog UDP input (System -> Inputs -> Syslog UDP, port `1514`) then e.g.
  `logger -n 127.0.0.1 -P 1514 -d "hello syslog"`

## Troubleshooting
- OpenSearch exits immediately -> set `vm.max_map_count` (above).
- No messages -> run `make setup`, check System -> Inputs is *Running*.
- Reset everything -> `make clean && make all`.
