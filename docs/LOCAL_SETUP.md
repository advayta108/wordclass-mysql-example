# LOCAL SETUP (Windows + Docker)

Общая точка входа по проекту: [README.md](../README.md) (Debian/Ubuntu, WSL, скрипты).

## 1) Предварительные требования
- Установлен Docker Desktop.
- Docker Desktop запущен.
- Порт `3306` свободен на локальной машине.
- Дамп расположен по пути `db/club-trim.dump`.

## 2) Запуск MySQL в Docker
Из корня проекта:

```powershell
docker run --name worldclass-mysql `
  -e MYSQL_ROOT_PASSWORD=root `
  -e MYSQL_DATABASE=worldclass `
  -p 3306:3306 `
  -d mysql:8.0
```

Проверка, что контейнер поднялся:

```powershell
docker ps
```

## 3) Импорт дампа
Выполнить импорт в созданную базу:

```powershell
Get-Content .\db\club-trim.dump | docker exec -i worldclass-mysql mysql -uroot -proot worldclass
```

Примечание: импорт может занять несколько минут.

## 4) Базовые проверки после импорта

Проверка, что ключевые таблицы есть:

```powershell
docker exec -i worldclass-mysql mysql -uroot -proot -D worldclass -e "SHOW TABLES LIKE 'r_people'; SHOW TABLES LIKE 'st_contracts'; SHOW TABLES LIKE 'st_sales'; SHOW TABLES LIKE 'st_services'; SHOW TABLES LIKE 'r_items'; SHOW TABLES LIKE 'r_item_types';"
```

Проверка количества строк:

```powershell
docker exec -i worldclass-mysql mysql -uroot -proot -D worldclass -e "SELECT 'r_people' AS tbl, COUNT(*) AS cnt FROM r_people UNION ALL SELECT 'st_contracts', COUNT(*) FROM st_contracts UNION ALL SELECT 'st_sales', COUNT(*) FROM st_sales UNION ALL SELECT 'st_services', COUNT(*) FROM st_services UNION ALL SELECT 'r_items', COUNT(*) FROM r_items UNION ALL SELECT 'r_item_types', COUNT(*) FROM r_item_types;"
```

## 5) Запуск SQL-запросов из задания
Файл с готовыми запросами:
- `sql/worldclass_task.sql`

Быстрый запуск всех запросов:

```powershell
Get-Content .\sql\worldclass_task.sql | docker exec -i worldclass-mysql mysql -uroot -proot -D worldclass
```

## 6) Остановка/удаление контейнера
Остановить:

```powershell
docker stop worldclass-mysql
```

Удалить контейнер:

```powershell
docker rm worldclass-mysql
```
