.PHONY: fix
fix: ## Fixes code style and applies automatic fixes to linters
	swiftformat .
	swift format . --recursive --in-place
	swiftlint --fix --quiet

.PHONY: lint
lint: ## Runs code style checks and linters
	swiftformat --lint .
	swift format lint . --recursive --strict
	swiftlint --strict
	periphery scan

.PHONY: gen
gen: ## Generates Xcode project
	source .env && tuist install && tuist generate

ANIME365_API_SOURCES := $(abspath Modules/Anime365APIClient/Sources/Anime365APIClient)

.PHONY: gen-anime365-api
gen-anime365-api: ## Regenerates the Anime365 client with swift-openapi-generator
	swift run --package-path $(ANIME365_API_SOURCES) swift-openapi-generator \
		generate "$(ANIME365_API_SOURCES)/openapi.yaml" \
		--config "$(ANIME365_API_SOURCES)/openapi-generator-config.yaml" \
		--output-directory "$(ANIME365_API_SOURCES)/Generated"
