-include .env
export

DB_URL = mysql://$(DB_USER):$(DB_PASS)@tcp($(DB_HOST):$(DB_PORT))/$(DB_NAME)?multiStatements=true
MIGRATE = migrate -path migrations -database "$(DB_URL)"

.PHONY: migrate-up migrate-down-1 migrate-version migrate-force migrate-new backup

migrate-up:
	$(MIGRATE) up

migrate-down-1:
	$(MIGRATE) down 1

migrate-version:
	$(MIGRATE) version

migrate-force:
	$(MIGRATE) force $(v)

migrate-new:
	migrate create -ext sql -dir migrations -seq $(name)

backup:
	mysqldump -h $(DB_HOST) -P $(DB_PORT) -u $(DB_USER) -p $(DB_NAME) > backup_$$(date +%Y%m%d_%H%M%S).sql
