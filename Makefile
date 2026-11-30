BUN ?= $(shell command -v bun 2>/dev/null)
BUN_VERSION := $(shell cat .bun-version 2>/dev/null)

# package.json scripts invoke `bun` again; put the selected Bun first on PATH so nested runs use the same version.
ifneq ($(findstring /,$(BUN)),)
export PATH := $(abspath $(dir $(BUN))):$(PATH)
endif

.DEFAULT_GOAL := help
.PHONY: help check-bun setup dev server host terminal-host tui web gui typecheck test test-terminal check build clean

help: ## List targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  make %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

check-bun:
	@test -n "$(BUN)" || (echo "bun is required; install Bun $(BUN_VERSION) before running the TypeScript runtime." >&2 && exit 1)
	@test -n "$(BUN_VERSION)" || (echo ".bun-version is missing or empty." >&2 && exit 1)
	@actual="$$("$(BUN)" --version)"; \
	if [ "$$actual" != "$(BUN_VERSION)" ]; then \
		echo "Bun $(BUN_VERSION) is required (.bun-version), but $(BUN) is $$actual." >&2; \
		echo "Install Bun $(BUN_VERSION), or run with BUN=/path/to/bun-$(BUN_VERSION)." >&2; \
		exit 1; \
	fi

setup: check-bun ## Download the pinned Otto package, install locked dependencies and enable git hooks
	git config core.hooksPath .githooks
	@$(BUN) run setup

dev: check-bun ## Run the host with the Vite dev server for the web UI
	@$(BUN) run dev-web

server: check-bun ## Run the HTTP host
	@$(BUN) run packages/host/src/main.ts

host: server

terminal-host: check-bun ## Run the NDJSON terminal host
	@$(BUN) run packages/host/src/terminal/main.ts

tui: check-bun ## Run the terminal UI
	@$(BUN) run --cwd apps/terminal src/main.tsx --repo-root ../..

web: check-bun ## Build the web UI and serve it from the host
	@$(BUN) run build-web
	@$(BUN) run packages/host/src/main.ts

gui: web

typecheck: check-bun ## Type-check host, terminal and web
	@$(BUN) run typecheck

test: check-bun ## Run package tests only
	@$(BUN) run test

test-terminal: check-bun ## Run terminal type-check and smoke scripts
	@$(BUN) run test-terminal

check: check-bun ## Type-check, tests, terminal smokes and docs checks (run before every commit)
	@$(BUN) run check
	python3 scripts/check-docs

build: typecheck ## Type-check and build the web UI

clean: ## Remove web build output and caches
	rm -rf apps/web/dist node_modules/.cache
