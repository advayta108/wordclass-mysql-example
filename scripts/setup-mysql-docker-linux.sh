#!/usr/bin/env bash
# Развёртывание MySQL в Docker (Debian / Ubuntu / WSL2 с установленным Docker).
# Запуск из корня репозитория: ./scripts/setup-mysql-docker-linux.sh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTAINER="${MYSQL_CONTAINER:-worldclass-mysql}"
ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-root}"
DB_NAME="${MYSQL_DATABASE:-worldclass}"
DUMP="${DUMP_PATH:-$ROOT_DIR/db/club-trim.dump}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Ошибка: Docker не найден. Установите Docker или используйте scripts/setup-mysql-native-debian.sh"
  exit 1
fi

if [[ ! -f "$DUMP" ]]; then
  echo "Ошибка: дамп не найден: $DUMP"
  exit 1
fi

if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Контейнер $CONTAINER уже существует. Остановите и удалите его или задайте MYSQL_CONTAINER."
  exit 1
fi

echo "Запуск контейнера $CONTAINER..."
docker run --name "$CONTAINER" \
  -e MYSQL_ROOT_PASSWORD="$ROOT_PASSWORD" \
  -e MYSQL_DATABASE="$DB_NAME" \
  -p "${MYSQL_PORT:-3306}:3306" \
  -d mysql:8.0

echo "Ожидание готовности MySQL..."
for i in {1..60}; do
  if docker exec "$CONTAINER" mysqladmin ping -h 127.0.0.1 -uroot -p"$ROOT_PASSWORD" --silent 2>/dev/null; then
    break
  fi
  if [[ "$i" -eq 60 ]]; then
    echo "Таймаут ожидания MySQL."
    exit 1
  fi
  sleep 2
done

echo "Импорт дампа (может занять несколько минут)..."
docker exec -i "$CONTAINER" mysql -uroot -p"$ROOT_PASSWORD" "$DB_NAME" < "$DUMP"

echo "Готово. Подключение: mysql -h 127.0.0.1 -P ${MYSQL_PORT:-3306} -uroot -p'$ROOT_PASSWORD' $DB_NAME"
