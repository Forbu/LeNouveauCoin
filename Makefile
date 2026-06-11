# ──────────────────────────────────────────────────────────────
#  LeNouveauCoin — convenience commands
# ──────────────────────────────────────────────────────────────

SHELL := /bin/bash
.DEFAULT_GOAL := help

DB_DSN_DEFAULT := "host=localhost user=lenouveaucoin password=lenouveaucoin dbname=lenouveaucoin port=5432 sslmode=disable TimeZone=Europe/Paris"

help: ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ── Database ──────────────────────────────────────────────────
db-up: ## Start Postgres in Docker
	docker compose up -d postgres

db-down: ## Stop Postgres
	docker compose down

db-logs: ## Tail Postgres logs
	docker compose logs -f postgres

db-psql: ## Open a psql shell in the container
	docker compose exec postgres psql -U lenouveaucoin -d lenouveaucoin

db-reset: ## Drop & recreate the DB (DATA LOSS)
	docker compose down -v
	docker compose up -d postgres

# ── Backend ───────────────────────────────────────────────────
be-deps: ## Download Go modules
	cd backend && go mod tidy

be-run: ## Run the Go API
	cd backend && go run ./cmd/server

be-build: ## Build the Go binary
	cd backend && go build -o bin/server ./cmd/server

be-test: ## Run Go tests
	cd backend && go test ./...

be-lint: ## Run go vet
	cd backend && go vet ./...

# ── Frontend ──────────────────────────────────────────────────
fe-deps: ## Install Flutter packages
	cd frontend && flutter pub get

fe-run: ## Run Flutter (Chrome)
	cd frontend && flutter run -d chrome --web-port=5173

fe-build-web: ## Build Flutter web
	cd frontend && flutter build web

fe-analyze: ## Analyze Flutter code
	cd frontend && flutter analyze

fe-codegen: ## Run build_runner (freezed, json, riverpod)
	cd frontend && dart run build_runner build --delete-conflicting-outputs

# ── All-in-one ────────────────────────────────────────────────
up: db-up be-deps fe-deps ## Bring up DB + install deps
	@echo "✅  DB up. Now run 'make be-run' and 'make fe-run' in two terminals."
