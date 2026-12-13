SHELL := /bin/bash
TF ?= terraform
ENVS := dev ai prod free
MODULES := network iam finops workstation
ALL_DIRS := bootstrap $(addprefix modules/,$(MODULES)) $(addprefix envs/,$(ENVS))

.PHONY: help fmt fmt-check validate test lint security check ssh-dev ssh-ai ssh-prod ssh-free start-% stop-%

help: ## Show available targets
	@grep -E '^[a-zA-Z0-9_%-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

fmt: ## Format all Terraform files recursively
	$(TF) fmt -recursive

fmt-check: ## Check Terraform formatting without modifying files
	$(TF) fmt -check -recursive -diff

validate: ## Initialize (backend=false) and validate bootstrap, modules, and envs
	@for dir in $(ALL_DIRS); do \
		echo "==> Validating $$dir"; \
		$(TF) -chdir="$$dir" init -backend=false -input=false >/dev/null; \
		$(TF) -chdir="$$dir" validate; \
	done

test: ## Run native Terraform tests (mocked providers)
	$(TF) init -backend=false -input=false
	$(TF) test -test-directory=tests

lint: ## Run TFLint across the repository
	tflint --init
	tflint --recursive

security: ## Run Trivy IaC security scan
	trivy config --severity HIGH,CRITICAL --exit-code 1 .

check: fmt-check validate test ## Run formatting, validation, and unit tests

ssh-dev: ## Connect to dev workstation via IAP
	@cd envs/dev && eval "$$($(TF) output -raw iap_ssh_command)"

ssh-ai: ## Connect to ai workstation via IAP
	@cd envs/ai && eval "$$($(TF) output -raw iap_ssh_command)"

ssh-prod: ## Connect to prod workstation via IAP
	@cd envs/prod && eval "$$($(TF) output -raw iap_ssh_command)"

ssh-free: ## Connect to free tier workstation via IAP
	@cd envs/free && eval "$$($(TF) output -raw iap_ssh_command)"

start-%: ## Start a stopped workstation (e.g. make start-dev)
	@cd envs/$* && eval "$$($(TF) output -raw start_command)"

stop-%: ## Stop a running workstation (e.g. make stop-dev)
	@cd envs/$* && eval "$$($(TF) output -raw stop_command)"
