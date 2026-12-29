GRADLE := ./gradlew
GATE := scripts/gate.sh

# An agent reads the gate output, so Gradle prints only what failed.
ifdef AI_AGENT
GRADLE_FLAGS := --quiet --console=plain
endif

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make [target]\n"} \
	/^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: check
check: compile ## Run every quality gate

.PHONY: compile
compile: ## Compile every variant, failing on any compiler warning
	@$(GATE) compiler $(GRADLE) $(GRADLE_FLAGS) compileDebugKotlin compileReleaseKotlin
