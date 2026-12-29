GRADLE := mise exec -- ./gradlew
GATE := scripts/gate.sh

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make [target]\n"} \
	/^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: format
format: ## Format every Kotlin and Gradle Kotlin DSL file
	$(GRADLE) spotlessApply

.PHONY: check
check: format-check lint android-lint compile test ## Run every quality gate

.PHONY: format-check
format-check: ## Fail on any unformatted Kotlin or Gradle Kotlin DSL file
	@$(GATE) formatting $(GRADLE) spotlessCheck

.PHONY: lint
lint: ## Run detekt with type resolution and the Compose rules, failing on any finding
	@$(GATE) detekt $(GRADLE) detektMain detektTest

.PHONY: android-lint
android-lint: ## Run Android Lint with every check on, failing on any warning
	@$(GATE) android-lint scripts/android-lint.sh $(GRADLE)

.PHONY: compile
compile: ## Build the debug app and compile release, failing on any compiler warning
	@$(GATE) compiler $(GRADLE) assembleDebug compileReleaseKotlin :detekt-rules:compileKotlin

.PHONY: test
test: ## Run the unit tests
	@$(GATE) tests $(GRADLE) test
