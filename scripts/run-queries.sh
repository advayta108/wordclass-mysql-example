#!/usr/bin/env bash
# Выполнение sql/worldclass_task.sql против локальной БД.
# Примеры:
#   MYSQL_USE_DOCKER=1 ./scripts/run-queries.sh
#   MYSQL_HOST=127.0.0.1 MYSQL_USER=worldclass MYSQL_PASSWORD=worldclass ./scripts/run-queries.sh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SQL_FILE="${SQL_FILE:-$ROOT_DIR/sql/worldclass_task.sql}"
DB_NAME="${MYSQL_DATABASE:-worldclass}"

if [[ ! -f "$SQL_FILE" ]]; then
  echo "Ошибка: файл не найден: $SQL_FILE"
  exit 1
fi

if [[ "${MYSQL_USE_DOCKER:-0}" == "1" ]]; then
  CONTAINER="${MYSQL_CONTAINER:-worldclass-mysql}"
  ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-root}"
  docker exec -i "$CONTAINER" mysql -uroot -p"$ROOT_PASSWORD" "$DB_NAME" < "$SQL_FILE"
  exit 0
fi

MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-root}"
export MYSQL_PWD="${MYSQL_PASSWORD:-}"

mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" "$DB_NAME" < "$SQL_FILE"
