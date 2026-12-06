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

ANIME365_KIT_MODULE := $(abspath Modules/Anime365Kit)

.PHONY: gen-anime365
gen-anime365: ## Regenerates the Anime365 client with swift-openapi-generator
	swift run --package-path $(ANIME365_KIT_MODULE) swift-openapi-generator \
		generate "$(ANIME365_KIT_MODULE)/openapi.yaml" \
		--config "$(ANIME365_KIT_MODULE)/openapi-generator-config.yaml" \
		--output-directory "$(ANIME365_KIT_MODULE)/Sources/Anime365Kit/Generated"
