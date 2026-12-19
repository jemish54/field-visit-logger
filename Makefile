# `make` runs the app. Uses fvm (pinned in .fvmrc) when it is installed.
FLUTTER ?= $(if $(shell command -v fvm),fvm flutter,flutter)
DART    ?= $(if $(shell command -v fvm),fvm dart,dart)

.DEFAULT_GOAL := run
.PHONY: run test check gen clean help

run: ## Run the app; boots a simulator or emulator if none is running
	@FLUTTER="$(FLUTTER)" sh tool/run.sh $(DEVICE)

test: ## Run the tests
	$(FLUTTER) test

check: ## Format check, static analysis and tests
	$(FLUTTER) pub get
	$(DART) format --output=none --set-exit-if-changed lib test
	$(FLUTTER) analyze
	$(FLUTTER) test

gen: ## Regenerate drift, freezed and Riverpod code
	$(FLUTTER) pub get
	$(DART) run build_runner build

clean: ## Remove build outputs
	$(FLUTTER) clean

help: ## List the commands
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{ printf "  make %-6s %s\n", $$1, $$2 }'
