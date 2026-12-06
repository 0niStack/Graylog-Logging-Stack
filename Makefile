COMPOSE ?= $(shell command -v podman-compose >/dev/null 2>&1 && echo podman-compose || echo docker compose)

.PHONY: init up setup down logs ps clean test

init:            ## create .env from template
	@test -f .env || cp .env.example .env
	@echo ".env ready"

up: init         ## start the stack
	$(COMPOSE) up -d --build

setup:           ## create the GELF input (run once Graylog is up)
	./scripts/setup-inputs.sh

all: up setup    ## up + setup

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f --tail=50

test:            ## send one test message via GELF UDP
	@echo -n '{"version":"1.1","host":"manual","short_message":"hello from make test","level":6,"_service":"test"}' | gzip -c | nc -u -w1 127.0.0.1 12201 && echo sent

down:
	$(COMPOSE) down

clean:           ## stop and delete all data
	$(COMPOSE) down -v
