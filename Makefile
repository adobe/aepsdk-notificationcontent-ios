export EXTENSION_NAME = AEPNotificationContent
export APP_NAME = DemoApp
CURRENT_DIRECTORY := ${CURDIR}
PROJECT_NAME = $(EXTENSION_NAME)
TARGET_NAME_XCFRAMEWORK = $(EXTENSION_NAME).xcframework
SCHEME_NAME_XCFRAMEWORK = AEPNotificationContentXCF

# Framework project: only used to build the release XCFramework.
FRAMEWORK_PROJECT = $(PROJECT_NAME).xcodeproj
# SPM test project: unit tests against the local package.
TEST_PROJECT = TestApps/AEPNotificationContentSPMTests/AEPNotificationContentSPMTests.xcodeproj
# Sample app project: DemoApp, its content and service extensions, and the UI tests.
APP_PROJECT = TestApps/AEPNotificationContentTestApp.xcodeproj

SIMULATOR_ARCHIVE_PATH = $(CURRENT_DIRECTORY)/build/ios_simulator.xcarchive/Products/Library/Frameworks/
SIMULATOR_ARCHIVE_DSYM_PATH = $(CURRENT_DIRECTORY)/build/ios_simulator.xcarchive/dSYMs/
IOS_ARCHIVE_PATH = $(CURRENT_DIRECTORY)/build/ios.xcarchive/Products/Library/Frameworks/
IOS_ARCHIVE_DSYM_PATH = $(CURRENT_DIRECTORY)/build/ios.xcarchive/dSYMs/
IOS_DEVICE_NAME ?= iPhone 18 Pro
IOS_VERSION ?= 27.0
IOS_DESTINATION = 'platform=iOS Simulator,name=$(IOS_DEVICE_NAME),OS=$(IOS_VERSION)'

setup-tools: install-githook

clean:
	(rm -rf build)

build:
	xcodebuild archive -project "$(FRAMEWORK_PROJECT)" -scheme $(SCHEME_NAME_XCFRAMEWORK) -archivePath "./build/ios.xcarchive" -sdk iphoneos -destination 'generic/platform=iOS' SKIP_INSTALL=NO BUILD_LIBRARIES_FOR_DISTRIBUTION=YES
	xcodebuild archive -project "$(FRAMEWORK_PROJECT)" -scheme $(SCHEME_NAME_XCFRAMEWORK) -archivePath "./build/ios_simulator.xcarchive" -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' SKIP_INSTALL=NO BUILD_LIBRARIES_FOR_DISTRIBUTION=YES

zip:
	cd build && zip -r -X $(PROJECT_NAME).xcframework.zip $(PROJECT_NAME).xcframework/
	swift package compute-checksum build/$(PROJECT_NAME).xcframework.zip

test: clean unit-test

unit-test:
	@echo "######################################################################"
	@echo "### Unit Testing"
	@echo "######################################################################"
	rm -rf "build/$(PROJECT_NAME).xcresult"
	xcodebuild test -project "$(TEST_PROJECT)" -scheme "UnitTests" -destination $(IOS_DESTINATION) -derivedDataPath build/out -resultBundlePath "build/$(PROJECT_NAME).xcresult" -enableCodeCoverage YES

# Standard target names called by the aepsdk-commons SPM workflow.
unit-test-ios: unit-test

test-ios: unit-test-ios

unit-test-tvos functional-test-tvos integration-test-tvos test-tvos:
	@echo "$@: skipped, $(PROJECT_NAME) supports iOS only"

functional-test-ios integration-test-ios:
	@echo "$@: skipped, $(PROJECT_NAME) has no functional or integration test bundles"

# UI tests drive the sample app and the content extension on a simulator.
ui-test:
	rm -rf "build/$(APP_NAME)UITests.xcresult"
	xcodebuild test -project "$(APP_PROJECT)" -scheme $(APP_NAME) -destination $(IOS_DESTINATION) -parallel-testing-enabled NO -derivedDataPath build/out -resultBundlePath "build/$(APP_NAME)UITests.xcresult"

build-sample-apps:
	xcodebuild build -project "$(APP_PROJECT)" -scheme $(APP_NAME) -destination 'generic/platform=iOS Simulator'
	xcodebuild build-for-testing -project "$(APP_PROJECT)" -scheme $(APP_NAME) -destination 'generic/platform=iOS Simulator'

# Kept as no-ops until the aepsdk-commons shared workflows stop calling them (see README).
ci-pod-install:
	@echo "ci-pod-install: no-op, $(PROJECT_NAME) no longer uses CocoaPods"

archive: _archive

ci-archive: _archive

_archive: clean build
	xcodebuild -create-xcframework \
		-framework "$(SIMULATOR_ARCHIVE_PATH)$(EXTENSION_NAME).framework" -debug-symbols "$(SIMULATOR_ARCHIVE_DSYM_PATH)$(EXTENSION_NAME).framework.dSYM" \
		-framework "$(IOS_ARCHIVE_PATH)$(EXTENSION_NAME).framework" -debug-symbols "$(IOS_ARCHIVE_DSYM_PATH)$(EXTENSION_NAME).framework.dSYM" \
		-output ./build/$(TARGET_NAME_XCFRAMEWORK)

check-test-setup:
	(sh ./Script/check-test-setup.sh)

# The SDK has no API baseline files.
api-check:
	@echo "api-check: skipped, $(PROJECT_NAME) has no API baselines"

format: lint-autocorrect swift-format

check-format:
	(swiftformat --lint $(PROJECT_NAME)/Sources --swiftversion 5.10)

install-swiftformat:
	(brew install swiftformat)

swift-format:
	(swiftformat $(PROJECT_NAME)/Sources --swiftversion 5.10)

lint-autocorrect:
	(swiftlint --fix $(PROJECT_NAME)/Sources)

lint: swift-lint check-format

swift-lint:
	(swiftlint lint $(PROJECT_NAME)/Sources)

check-version:
	(sh ./Script/version.sh $(VERSION))

test-SPM-integration:
	(sh ./Script/test-SPM.sh)

# Only the SDK target reads AEPNOTIFICATIONCONTENT_SWIFT_VERSION, so nothing else switches to Swift 6.
build-swift6:
	xcodebuild build -project "$(FRAMEWORK_PROJECT)" -scheme $(PROJECT_NAME) -destination 'generic/platform=iOS Simulator' AEPNOTIFICATIONCONTENT_SWIFT_VERSION=6.0

test-swift6-consumer:
	(sh ./Script/test-swift6-consumer.sh)

# swift build reads only Package.swift; xcodebuild would open the root .xcodeproj, which Xcode 15.4 cannot read.
build-min-toolchain:
	swift build --scratch-path build/min-toolchain-ios --sdk "$$(xcrun --sdk iphonesimulator --show-sdk-path)" --triple arm64-apple-ios15.0-simulator

test-podspec:
	@echo "test-podspec: no-op, $(PROJECT_NAME) no longer ships a podspec"

# used to test update-versions.sh script locally
test-versions:
	(sh ./Script/update-versions.sh -n NotificationContent -v 5.9.9)