FROM mysql:8.0

# Значения можно переопределить через docker-compose/.env
ENV MYSQL_DATABASE=worldclass

# UTF-8 defaults for both server and mysql client inside container
COPY docker/mysql-server-utf8.cnf /etc/mysql/conf.d/10-mysql-server-utf8.cnf
COPY docker/mysql-client-utf8.cnf /etc/mysql/conf.d/20-mysql-client-utf8.cnf

# Автоинициализация при первом старте контейнера (если volume пустой)
COPY db/club-trim.dump /docker-entrypoint-initdb.d/01-club-trim.sql

# SQL из тестового задания кладем в образ для удобного запуска
COPY sql/worldclass_task.sql /opt/worldclass/worldclass_task.sql
