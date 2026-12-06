# Documentation shortcuts. Every command runs in the Compose `node` container.
# Usage: `make help`

PORT   ?= 3333
LOCALE ?= en

RUN       = docker compose run --rm -w /app/docs
RUN_PORT  = docker compose run --rm -p $(PORT):3000 -w /app/docs

.DEFAULT_GOAL := help
.PHONY: help install dev dev-ru build serve preview lint format clear

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "  Variables: PORT=$(PORT) LOCALE=$(LOCALE)  (e.g. make dev LOCALE=ru PORT=4000)"

install: ## Install Docusaurus dependencies
	$(RUN) node npm install

dev: ## Dev server with hot reload, one locale only (LOCALE=en|ru)
	@echo "Open http://localhost:$(PORT)/$(if $(filter-out en,$(LOCALE)),$(LOCALE)/,)"
	$(RUN_PORT) node npx docusaurus start --host 0.0.0.0 --port 3000 --locale $(LOCALE)

dev-ru: ## Dev server for the Russian locale
	@$(MAKE) --no-print-directory dev LOCALE=ru

build: ## Build the production site (all locales)
	$(RUN) node npx docusaurus build

serve: ## Serve the built site; the language switcher works here
	@echo "Open http://localhost:$(PORT)"
	$(RUN_PORT) node npx docusaurus serve --host 0.0.0.0 --port 3000 --no-open

preview: build serve ## Build and serve all locales

lint: ## Lint the docs
	$(RUN) node npm run lint

format: ## Format the docs
	$(RUN) node npm run format

clear: ## Clear the Docusaurus cache
	$(RUN) node npx docusaurus clear
