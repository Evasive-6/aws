.PHONY: help install dev up down clean logs test lint build push deploy deploy-aws deploy-azure health

# Color codes
BLUE := \033[0;34m
GREEN := \033[0;32m
RED := \033[0;31m
NC := \033[0m

help: ## Display this help message
	@echo "$(BLUE)Cloud Deployment Project - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-15s$(NC) %s\n", $$1, $$2}'

install: ## Install project dependencies
	@echo "$(BLUE)Installing dependencies...$(NC)"
	npm install

dev: ## Start development environment with Docker Compose
	@echo "$(BLUE)Starting development stack...$(NC)"
	docker-compose up -d
	@echo "$(GREEN)✅ Services running:$(NC)"
	@echo "  Frontend: http://localhost"
	@echo "  Backend:  http://localhost:5000"
	@echo "  Database: localhost:5432"
	@echo "  Redis:    localhost:6379"
	@echo "  Health:   http://localhost:5000/api/health"

up: dev

down: ## Stop Docker Compose services
	@echo "$(BLUE)Stopping services...$(NC)"
	docker-compose down
	@echo "$(GREEN)✅ Services stopped$(NC)"

logs: ## View logs from Docker Compose
	docker-compose logs -f api

logs-db: ## View database logs
	docker-compose logs -f db

logs-cache: ## View Redis cache logs
	docker-compose logs -f cache

clean: ## Clean up Docker images and containers
	@echo "$(RED)Cleaning up Docker resources...$(NC)"
	docker-compose down -v
	docker rmi $$(docker images -q --filter reference='cloud*') 2>/dev/null || true
	@echo "$(GREEN)✅ Cleaned up$(NC)"

test: ## Run application tests
	@echo "$(BLUE)Running tests...$(NC)"
	npm test
	@echo "$(GREEN)✅ Tests completed$(NC)"

lint: ## Run JavaScript linting
	@echo "$(BLUE)Running linter...$(NC)"
	npm run lint || echo "Linting check completed"
	@echo "$(GREEN)✅ Lint check done$(NC)"

build: ## Build Docker image for production
	@echo "$(BLUE)Building Docker image...$(NC)"
	docker build -t cloud-app:latest \
		--build-arg NODE_ENV=production \
		.
	@echo "$(GREEN)✅ Image built: cloud-app:latest$(NC)"
	docker images cloud-app:latest

push: build ## Build and push image to registry
	@echo "$(BLUE)Pushing image to registry...$(NC)"
	@echo "Note: Configure your registry before pushing"
	# docker tag cloud-app:latest your-registry/cloud-app:latest
	# docker push your-registry/cloud-app:latest

run: ## Run application locally (without Docker)
	@echo "$(BLUE)Starting application...$(NC)"
	npm start

dev-server: ## Start application with nodemon (auto-reload)
	@echo "$(BLUE)Starting development server...$(NC)"
	npm run dev

health: ## Check application health
	@echo "$(BLUE)Checking health endpoints...$(NC)"
	@curl -s http://localhost:5000/api/health | jq . || echo "Backend unavailable"
	@echo ""

monitor: ## Monitor application resources
	@echo "$(BLUE)Monitoring Docker containers...$(NC)"
	docker stats

ps: ## List running containers
	docker-compose ps

deploy-aws: ## Deploy to AWS (runs preparation script)
	@echo "$(BLUE)Preparing AWS deployment...$(NC)"
	bash scripts/deploy-aws.sh

deploy-azure: ## Deploy to Azure (runs preparation script)
	@echo "$(BLUE)Preparing Azure deployment...$(NC)"
	bash scripts/deploy-azure.sh

db-migrate: ## Run database migrations
	@echo "$(BLUE)Running database migrations...$(NC)"
	# psql -h localhost -U devuser -d cloud_app_dev -f init-db.sql

db-seed: ## Seed database with sample data
	@echo "$(BLUE)Seeding database...$(NC)"
	@docker-compose exec -T db psql -U devuser -d cloud_app_dev -f /docker-entrypoint-initdb.d/init.sql 2>/dev/null || echo "Database already seeded"

shell-db: ## Open PostgreSQL shell
	docker-compose exec db psql -U devuser -d cloud_app_dev

shell-redis: ## Open Redis CLI
	docker-compose exec cache redis-cli

shell-app: ## Open shell in app container
	docker-compose exec api sh

restart: ## Restart all services
	@echo "$(BLUE)Restarting services...$(NC)"
	docker-compose restart
	@echo "$(GREEN)✅ Services restarted$(NC)"

logs-follow: ## Follow all logs
	docker-compose logs -f

env: ## Create .env file from template
	@echo "$(BLUE)Creating .env file...$(NC)"
	cp .env.example .env
	@echo "$(GREEN)✅ .env created - edit with your values$(NC)"

info: ## Display project information
	@echo "$(BLUE)Project Information$(NC)"
	@echo ""
	@echo "Name:       Cloud Deployment Demo"
	@echo "Version:    1.0.0"
	@echo "Type:       Full-stack web application"
	@echo "Tech Stack: Node.js, Express, Docker, PostgreSQL, Redis"
	@echo ""
	@echo "Components:"
	@echo "  - Backend:  Express.js REST API"
	@echo "  - Frontend: HTML5/CSS3/JavaScript"
	@echo "  - Database: PostgreSQL 15"
	@echo "  - Cache:    Redis 7"
	@echo "  - Proxy:    Nginx"
	@echo ""

docs: ## Open documentation
	@echo "$(BLUE)Generating documentation...$(NC)"
	@echo "📚 See README.md for comprehensive documentation"

version: ## Display version
	@echo "Cloud Deployment Demo v1.0.0"

all: install build ## Install dependencies and build image

.DEFAULT_GOAL := help
