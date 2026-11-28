PROJECT := PlantPlant.xcodeproj
SCHEME  := PlantPlant
IOS_DEST := platform=iOS Simulator,name=iPhone 17 Pro

.DEFAULT_GOAL := help

.PHONY: help
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

.PHONY: generate
generate: ## Regenerate the Xcode project from project.yml
	xcodegen generate

$(PROJECT): project.yml
	xcodegen generate

.PHONY: build
build: $(PROJECT) ## Build for the iOS Simulator
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination '$(IOS_DEST)' -configuration Debug build

.PHONY: test
test: $(PROJECT) ## Run the Swift Testing suites in the Simulator
	xcodebuild test -project $(PROJECT) -scheme $(SCHEME) -destination '$(IOS_DEST)' 2>&1 | grep -E '✔|✘'

.PHONY: check
check: build test ## Everything CI would run

.PHONY: clean
clean: ## Remove build products and the generated project
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) clean 2>/dev/null || true
	rm -rf $(PROJECT)
