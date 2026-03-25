SHELL := /bin/bash

MYSQL_CONTAINER ?= worldclass-mysql
MYSQL_DATABASE ?= worldclass
MYSQL_ROOT_PASSWORD ?= root

.PHONY: help all up down restart logs ps wait shell mysql run-sql run-sql-utf8 import reset status

help:
	@echo "Available targets:"
	@echo "  make all       - up + wait + run-sql-utf8"
	@echo "  make up        - build and start MySQL via docker compose"
	@echo "  make wait      - wait until MySQL is ready"
	@echo "  make status    - container and health status"
	@echo "  make run-sql   - run sql/worldclass_task.sql"
	@echo "  make import    - re-import db/club-trim.dump"
	@echo "  make shell     - open bash in container"
	@echo "  make mysql     - open mysql client in container"
	@echo "  make logs      - mysql service logs"
	@echo "  make down      - stop and remove containers"
	@echo "  make reset     - down + remove volume (full re-init)"

all: up wait run-sql-utf8

up:
	docker compose up -d --build

down:
	docker compose down

restart: down up wait

logs:
	docker compose logs -f mysql

ps:
	docker compose ps

status:
	docker compose ps
	@docker inspect --format='health={{if .State.Health}}{{.State.Health.Status}}{{else}}n/a{{end}}' "$(MYSQL_CONTAINER)" 2>/dev/null || true

wait:
	@echo "Waiting for MySQL readiness..."
	@for i in {1..60}; do \
		if docker compose exec -T mysql mysqladmin ping -h 127.0.0.1 -uroot -p"$(MYSQL_ROOT_PASSWORD)" --silent >/dev/null 2>&1; then \
			echo "MySQL is ready"; \
			exit 0; \
		fi; \
		sleep 2; \
	done; \
	echo "Timed out waiting for MySQL"; \
	exit 1

shell:
	docker compose exec mysql bash

mysql:
	docker compose exec mysql mysql -uroot -p"$(MYSQL_ROOT_PASSWORD)" "$(MYSQL_DATABASE)"

run-sql:
	docker compose exec -T mysql mysql -uroot -p"$(MYSQL_ROOT_PASSWORD)" "$(MYSQL_DATABASE)" < sql/worldclass_task.sql

run-sql-utf8:
	docker compose exec -T mysql mysql --default-character-set=utf8mb4 -uroot -p"$(MYSQL_ROOT_PASSWORD)" "$(MYSQL_DATABASE)" < sql/worldclass_task.sql

import:
	docker compose exec -T mysql mysql -uroot -p"$(MYSQL_ROOT_PASSWORD)" "$(MYSQL_DATABASE)" < db/club-trim.dump

reset:
	docker compose down -v
