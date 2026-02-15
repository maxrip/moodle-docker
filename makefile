DOCKER_COMPOSE = docker compose
ENV_FILES = .env db_pg.env app.env


ifneq ($(shell tput colors 2>/dev/null),)
GREEN  = $(shell tput setaf 2)
YELLOW = $(shell tput setaf 3)
RED    = $(shell tput setaf 1)
BLUE   = $(shell tput setaf 4)
NC     = $(shell tput sgr0)
else
GREEN  = ""
YELLOW = ""
RED    = ""
BLUE   = ""
NC     = ""
endif


get_existing_envs = $(foreach file,$(ENV_FILES),$(if $(wildcard $(file)),--env-file $(file),))


get_env_params = $(call get_existing_envs)


get_env_list = $(foreach file,$(ENV_FILES),$(if $(wildcard $(file)),$(file) ))


check-docker:
	@command -v docker >/dev/null 2>&1 || { echo "$(RED)Docker не установлен!$(NC)" >&2; exit 1; }


help:
	@echo "$(YELLOW)Available commands:$(NC)"
	@echo "  $(GREEN)make up$(NC)                  - Start services"
	@echo "  $(GREEN)make down$(NC)                - Stop services"
	@echo "  $(GREEN)make restart$(NC)             - Restart services"
	@echo "  $(GREEN)make logs$(NC)                - Show logs"
	@echo "  $(GREEN)make logs-f$(NC)              - Follow logs in real time"
	@echo "  $(GREEN)make ps$(NC)                  - Show container status"
	@echo "  $(GREEN)make build$(NC)               - Rebuild images"
	@echo "  $(GREEN)make exec service=name$(NC)   - Enter container"
	@echo "  $(GREEN)make clean$(NC)               - Stop and remove everything"
	@echo "  $(GREEN)make env-list$(NC)            - Show used env files"
	@echo ""


env-list:
	@echo "$(YELLOW)Used env files:$(NC)"
	@for file in $(ENV_FILES); do \
		if [ -f "$$file" ]; then \
			echo "  $(GREEN)✓ $$file$(NC)"; \
		else \
			echo "  $(RED)✗ $$file$(NC)"; \
		fi \
	done
	@EXISTING="$(call get_env_list)"; \
	if [ -n "$$EXISTING" ]; then \
		echo "$(BLUE)Will be used:$(NC) $$EXISTING"; \
	else \
		echo "$(YELLOW)No env files found$(NC)"; \
	fi


up: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	ENV_LIST="$(call get_env_list)"; \
	if [ -n "$$ENV_LIST" ]; then \
		echo "$(GREEN)▶ Using files: $$ENV_LIST$(NC)"; \
		$(DOCKER_COMPOSE) $$ENV_PARAMS up -d; \
	else \
		echo "$(YELLOW)▶ Starting without env files$(NC)"; \
		$(DOCKER_COMPOSE) up -d; \
	fi
	@echo "$(GREEN)✓ Services started$(NC)"


down: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	ENV_LIST="$(call get_env_list)"; \
	if [ -n "$$ENV_LIST" ]; then \
		echo "$(YELLOW)▶ Stopping with files: $$ENV_LIST$(NC)"; \
		$(DOCKER_COMPOSE) $$ENV_PARAMS down; \
	else \
		$(DOCKER_COMPOSE) down; \
	fi
	@echo "$(GREEN)✓ Services stopped$(NC)"


restart: down up
	@echo "$(GREEN)✓ Services restarted$(NC)"


logs: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	$(DOCKER_COMPOSE) $$ENV_PARAMS logs


logs-f: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	$(DOCKER_COMPOSE) $$ENV_PARAMS logs -f


ps: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	$(DOCKER_COMPOSE) $$ENV_PARAMS ps


build: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	ENV_LIST="$(call get_env_list)"; \
	if [ -n "$$ENV_LIST" ]; then \
		echo "$(YELLOW)▶ Building with files: $$ENV_LIST$(NC)"; \
		$(DOCKER_COMPOSE) $$ENV_PARAMS build; \
	else \
		$(DOCKER_COMPOSE) build; \
	fi
	@echo "$(GREEN)✓ Images rebuilt$(NC)"


exec: check-docker
	@if [ -z "$(service)" ]; then \
		echo "$(RED)Specify service: make exec service=app$(NC)"; \
		exit 1; \
	fi
	@ENV_PARAMS="$(call get_env_params)"; \
	ENV_LIST="$(call get_env_list)"; \
	if [ -n "$$ENV_LIST" ]; then \
		$(DOCKER_COMPOSE) $$ENV_PARAMS exec $(service) /bin/sh || \
		$(DOCKER_COMPOSE) $$ENV_PARAMS exec $(service) /bin/bash; \
	else \
		$(DOCKER_COMPOSE) exec $(service) /bin/sh || \
		$(DOCKER_COMPOSE) exec $(service) /bin/bash; \
	fi

clean: check-docker
	@echo "$(YELLOW)⚠ Warning: All containers, networks and volumes will be removed!$(NC)"
	@read -p "Continue? (y/N) " -n 1 -r ANSWER; \
	echo ""; \
	if [ "$$ANSWER" = "y" ] || [ "$$ANSWER" = "Y" ]; then \
		ENV_PARAMS="$(call get_env_params)"; \
		ENV_LIST="$(call get_env_list)"; \
		if [ -n "$$ENV_LIST" ]; then \
			echo "$(YELLOW)▶ Cleaning with files: $$ENV_LIST$(NC)"; \
			$(DOCKER_COMPOSE) $$ENV_PARAMS down -v --remove-orphans; \
		else \
			$(DOCKER_COMPOSE) down -v --remove-orphans; \
		fi; \
		echo "$(GREEN)✓ Cleanup completed$(NC)"; \
	else \
		echo "$(YELLOW)Cancelled$(NC)"; \
	fi


config: check-docker
	@ENV_PARAMS="$(call get_env_params)"; \
	ENV_LIST="$(call get_env_list)"; \
	if [ -n "$$ENV_LIST" ]; then \
		echo "$(YELLOW)Configuration with files: $$ENV_LIST$(NC)"; \
		$(DOCKER_COMPOSE) $$ENV_PARAMS config; \
	else \
		$(DOCKER_COMPOSE) config; \
	fi

.DEFAULT_GOAL := help

.PHONY: help check-docker up down restart logs logs-f ps build exec clean config env-list