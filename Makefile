GRADLE := mise exec -- ./gradlew
GATE := scripts/gate.sh

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make [target]\n"} \
	/^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: check
check: compile ## Run every quality gate

.PHONY: compile
compile: ## Build the debug app and compile release, failing on any compiler warning
	@$(GATE) compiler $(GRADLE) assembleDebug compileReleaseKotlin
