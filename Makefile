# swift-format has no directory exclusions in its configuration.
FIND_SWIFT_FILES := find . -type d ! -name . \( -name '.*' -o -name build -o -name Derived -o -name DerivedData \) -prune -o -type f -name '*.swift'

.PHONY: fix
fix: ## Fixes code style and applies automatic fixes to linters
	swiftformat .
	$(FIND_SWIFT_FILES) -exec swift format --in-place -- {} +
	swiftlint --fix --quiet

.PHONY: lint
lint: ## Runs code style checks and linters
	swiftformat --lint .
	$(FIND_SWIFT_FILES) -exec swift format lint --strict -- {} +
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

SHIKIMORI_KIT_MODULE := $(abspath Modules/ShikimoriKit)

.PHONY: gen-shikimori
gen-shikimori: ## Regenerates the Shikimori client with swift-openapi-generator
	swift run --package-path $(ANIME365_KIT_MODULE) swift-openapi-generator \
		generate "$(SHIKIMORI_KIT_MODULE)/openapi.yaml" \
		--config "$(SHIKIMORI_KIT_MODULE)/openapi-generator-config.yaml" \
		--output-directory "$(SHIKIMORI_KIT_MODULE)/Sources/ShikimoriKit/Generated"
