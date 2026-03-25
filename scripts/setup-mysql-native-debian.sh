#!/usr/bin/env bash
# Установка MySQL Server из репозитория Debian/Ubuntu и импорт дампа.
# Требуются права sudo. Запуск: ./scripts/setup-mysql-native-debian.sh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB_NAME="${MYSQL_DATABASE:-worldclass}"
DUMP="${DUMP_PATH:-$ROOT_DIR/db/club-trim.dump}"
DB_USER="${MYSQL_APP_USER:-worldclass}"
DB_PASS="${MYSQL_APP_PASSWORD:-worldclass}"

if [[ ! -f "$DUMP" ]]; then
  echo "Ошибка: дамп не найден: $DUMP"
  exit 1
fi

if [[ "${SKIP_APT_INSTALL:-0}" != "1" ]]; then
  echo "Установка mysql-server..."
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq mysql-server
  sudo systemctl enable --now mysql
fi

echo "Создание БД и пользователя..."
sudo mysql -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8 COLLATE utf8_general_ci;"
sudo mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
sudo mysql -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost'; FLUSH PRIVILEGES;"

echo "Импорт дампа (может занять несколько минут)..."
sudo mysql "$DB_NAME" < "$DUMP"

echo "Готово."
echo "  root (через sudo): sudo mysql $DB_NAME"
echo "  приложение: mysql -u $DB_USER -p'$DB_PASS' $DB_NAME"
