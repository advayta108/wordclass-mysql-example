# World Class — тестовое задание (MySQL + SQL)

Развёртывание дампа `db/club-trim.dump` на **localhost**, готовые **SQL-запросы** по ТЗ и документация.

## Структура проекта

| Путь | Назначение |
|------|------------|
| `db/club-trim.dump` | Дамп БД |
| `sql/worldclass_task.sql` | 4 запроса: долги, остатки услуг, даты (доп. задание) |
| `Dockerfile` | Образ MySQL c автоинициализацией из дампа |
| `docker-compose.yml` | Кросс-платформенный запуск MySQL (Linux/WSL/Windows) |
| `Makefile` | Единые команды запуска (`make up`, `make run-sql` и т.д.) |
| `.env.example` | Пример переменных окружения для Docker/скриптов |
| `docs/LOCAL_SETUP.md` | Windows + Docker Desktop (PowerShell) |
| `docs/REPORT.md` | Текст отчёта о работе (Markdown → Word) |
| `docs/FINAL_RESPONSE_TEMPLATE.md` | Шаблон ответа о продолжении сотрудничества |
| `docs/SCHEMA_MAPPING.md` | Связи таблиц и полей по схеме дампа |
| `scripts/setup-mysql-docker-linux.sh` | Docker на Linux (Debian/Ubuntu, WSL2) |
| `scripts/setup-mysql-native-debian.sh` | Нативный `mysql-server` через APT + импорт |
| `scripts/run-queries.sh` | Запуск `worldclass_task.sql` |

## Требования ТЗ (кратко)

- Задолженность: ФИО, номер контракта, сумма долга.
- Остатки услуг: ФИО, контракт, услуга, тип, количество, сумма остатка.
- Дополнительно: дата возникновения задолженности, дата покупки услуги.

Основные таблицы: `r_people`, `st_contracts`, `st_sales`, `st_services`, `r_items`, `r_item_types`; для дат используется `st_operations` (см. `docs/SCHEMA_MAPPING.md`).

---

## Рекомендуемый запуск (кросс-платформенно)

Важно: файл дампа `db/club-trim.dump` не хранится в Git (исключен через `.gitignore`, т.к. большой файл для GitHub).
Перед запуском положите дамп вручную по пути:

```text
db/club-trim.dump
```

Если дамп лежит в другом месте, укажите путь через переменную `DUMP_PATH`.

Минимальный сценарий для Linux / WSL / Windows (Docker Desktop):

```bash
cp .env.example .env
make all
```

Если нужно полностью "с нуля" (остановить старый контейнер и удалить старые данные):

```bash
make reset
make all
```

Полезные команды:

```bash
make status    # состояние контейнера и health
make mysql     # открыть mysql-cli
make logs      # логи сервиса
make down      # остановить контейнер
make reset     # удалить контейнер и volume (чистый старт)
make run-sql-utf8  # запуск SQL с utf8mb4 для корректной кириллицы
```

> На Windows используйте `make` из WSL/Git Bash/MSYS2, либо запускайте эквивалентные команды `docker compose` напрямую.

---

## Быстрый старт: Debian / Ubuntu (Docker)

Из каталога репозитория:

```bash
chmod +x scripts/*.sh
./scripts/setup-mysql-docker-linux.sh
```

Переменные окружения (опционально):

- `MYSQL_CONTAINER` — имя контейнера (по умолчанию `worldclass-mysql`)
- `MYSQL_ROOT_PASSWORD` — пароль root (по умолчанию `root`)
- `MYSQL_DATABASE` — имя БД (по умолчанию `worldclass`)
- `DUMP_PATH` — путь к дампу
- `MYSQL_PORT` — порт на хосте (по умолчанию `3306`)

Выполнить запросы задания:

```bash
MYSQL_USE_DOCKER=1 ./scripts/run-queries.sh
```

---

## Быстрый старт: Debian / Ubuntu (нативный MySQL)

Устанавливает пакет `mysql-server`, создаёт БД и пользователя `worldclass` / `worldclass`, импортирует дамп:

```bash
chmod +x scripts/*.sh
./scripts/setup-mysql-native-debian.sh
```

Переменные:

- `SKIP_APT_INSTALL=1` — пропустить `apt install` (если MySQL уже установлен)
- `MYSQL_DATABASE`, `DUMP_PATH`, `MYSQL_APP_USER`, `MYSQL_APP_PASSWORD`

Запросы:

```bash
export MYSQL_USER=worldclass
export MYSQL_PASSWORD=worldclass
./scripts/run-queries.sh
```

Подключение от root через сокет (типично для Ubuntu):

```bash
sudo mysql worldclass
```

---

## WSL (Windows Subsystem for Linux)

### Вариант A: Docker в WSL2

1. Установите [WSL2](https://learn.microsoft.com/windows/wsl/install) и дистрибутив **Ubuntu**.
2. Установите Docker **внутри WSL** ([Docker Engine для Ubuntu](https://docs.docker.com/engine/install/ubuntu/)) или используйте **Docker Desktop** с включённой интеграцией WSL2.
3. Склонируйте/скопируйте проект в файловую систему Linux, например `~/projects/WordClass` (не только `\\wsl.localhost\...` из Windows — так быстрее импорт больших дампов).
4. Выполните:

```bash
cd ~/projects/WordClass   # ваш путь
make up
make wait
make run-sql-utf8
```

С Windows к контейнеру в WSL2 обычно можно подключиться по `localhost:3306`, если порт проброшен как в скрипте.

### Вариант B: Нативный MySQL только в WSL

```bash
chmod +x scripts/*.sh
./scripts/setup-mysql-native-debian.sh
```

**Замечание:** в некоторых сборках WSL служба `systemctl` недоступна. Если после установки MySQL не запускается:

```bash
sudo service mysql start
# или
sudo /etc/init.d/mysql start
```

При необходимости включите systemd в WSL2 ([документация Microsoft](https://learn.microsoft.com/windows/wsl/systemd)).

### Вариант C: Проект на диске Windows (`/mnt/c/...`)

Работает, но импорт большого дампа через `/mnt/c` может быть **медленным**. Предпочтительно держать репозиторий в домашнем каталоге Linux внутри WSL.

---

## Windows (без WSL): Docker Desktop

Вариант 1: через WSL/Git Bash с `make`:

```bash
make up
make wait
make run-sql
```

Вариант 2: PowerShell-команды — см. [docs/LOCAL_SETUP.md](docs/LOCAL_SETUP.md).

---

## Проверка после импорта

```bash
# Docker
docker exec -i worldclass-mysql mysql -uroot -proot -D worldclass -e \
  "SELECT COUNT(*) AS people FROM r_people; SELECT COUNT(*) AS contracts FROM st_contracts;"
```

```bash
# Нативно
sudo mysql worldclass -e "SELECT COUNT(*) FROM r_people;"
```

---

## Отчёт и сопроводительные материалы

- Текст отчёта: [docs/REPORT.md](docs/REPORT.md) — скопируйте в Microsoft Word и сохраните как `.docx`.
- Шаблон ответа о продолжении: [docs/FINAL_RESPONSE_TEMPLATE.md](docs/FINAL_RESPONSE_TEMPLATE.md).

Про PHP / JavaScript / TypeScript: по ТЗ этап — **СУБД MySQL и SQL**; приложение писать не требуется. TypeScript пригодится на следующих этапах вакансии (React и т.д.), к этому заданию не обязателен.

---

## Лицензия и данные

Дамп используется только в рамках тестового задания; не публикуйте персональные данные из БД.
