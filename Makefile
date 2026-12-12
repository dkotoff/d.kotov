PG_USER    := postgres
DB_NAME    := d.kotov
DB_SERVICE := postgres
NATIVE_DUMP := $(DB_NAME).sql

DOCKER := docker compose exec -T -e PGPASSWORD=postgres $(DB_SERVICE)
PSQL   := $(DOCKER) psql -v ON_ERROR_STOP=1 -U $(PG_USER)

.PHONY: db dump dump_native restore psql up down clean queries query

db: up
	@until $(DOCKER) pg_isready -U $(PG_USER) -d postgres >/dev/null 2>&1; do \
	  echo "waiting for postgres..."; sleep 1; \
	done
	$(PSQL) -d postgres -c "DROP DATABASE IF EXISTS \"$(DB_NAME)\" WITH (FORCE);"
	$(PSQL) -d postgres -c "CREATE DATABASE \"$(DB_NAME)\" ENCODING 'UTF8' TEMPLATE template0;"
	$(PSQL) -d $(DB_NAME) -f db/schema.sql -f db/seed.sql

dump:
	$(DOCKER) pg_dump -Fp -E UTF8 --no-owner --no-privileges -U $(PG_USER) -d $(DB_NAME) -f $(NATIVE_DUMP)

restore:
	$(DOCKER) pg_restore -d $(DB_NAME) --no-owner --no-privileges --clean --if-exists $(DUMPFILE)

query:
	@if [ -z "$(filter-out $@,$(MAKECMDGOALS))" ]; then \
		echo "Укажите имя файла: make query 01_easy"; exit 1; \
	fi
	$(PSQL) -d $(DB_NAME) -f "queries/$(filter-out $@,$(MAKECMDGOALS)).sql"

#костыль
%:
	@:

psql:
	docker compose exec $(DB_SERVICE) psql -U $(PG_USER) -d $(DB_NAME)

up:
	docker compose up -d

down:
	docker compose down

clean:
	docker compose down -v
