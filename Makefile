# AEPTestUtils is distributed via Swift Package Manager only.

SCHEME = AEPTestUtils
# SPM test project: local AEPTestUtils (../..) + AEPCore/AEPServices resolved by URL, same requirement as Package.swift.
TEST_PROJECT = TestApps/AEPTestUtilsSPMTests/AEPTestUtilsSPMTests.xcodeproj
TEST_SCHEME = AEPTestUtilsSPMTests
IOS_DESTINATION ?= platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0
TVOS_DESTINATION ?= platform=tvOS Simulator,name=Apple TV 4K (3rd generation),OS=27.0
# Keep DerivedData outside of TCC-protected folders (e.g. ~/Documents) so the simulator can load the test bundle.
DERIVED_DATA_PATH ?= $(HOME)/Library/Developer/Xcode/DerivedData/AEPTestUtils
RESULTS_DIR = build/results

setup-tools: install-githook

install-githook:
	git config core.hooksPath .githooks

clean:
	rm -rf build .build

resolve:
	xcodebuild -resolvePackageDependencies -scheme $(SCHEME)

build-ios:
	xcodebuild build -scheme $(SCHEME) -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_DATA_PATH)

build-tvos:
	xcodebuild build -scheme $(SCHEME) -configuration Debug -destination 'generic/platform=tvOS Simulator' -derivedDataPath $(DERIVED_DATA_PATH)

build: build-ios build-tvos

# Runs the tests from the SPM test project.
unit-test-ios:
	rm -rf $(RESULTS_DIR)/ios.xcresult
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination '$(IOS_DESTINATION)' -derivedDataPath $(DERIVED_DATA_PATH) -resultBundlePath $(RESULTS_DIR)/ios.xcresult -parallel-testing-enabled NO -enableCodeCoverage YES

unit-test-tvos:
	rm -rf $(RESULTS_DIR)/tvos.xcresult
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination '$(TVOS_DESTINATION)' -derivedDataPath $(DERIVED_DATA_PATH) -resultBundlePath $(RESULTS_DIR)/tvos.xcresult -parallel-testing-enabled NO -enableCodeCoverage YES

test: unit-test-ios unit-test-tvos

# Compiles the AEPTestUtils sources in Swift 6 language mode (temporary Swift 6 package, see Script/test-swift6.sh).
build-swift6:
	(sh ./Script/test-swift6.sh build)

# Builds a Swift 6 test target that uses AEPTestUtils from this checkout.
test-swift6-consumer:
	(sh ./Script/test-swift6.sh consumer)

# Verifies the package still builds with the minimum supported toolchain (run on Xcode 15.4 in CI).
build-min-toolchain: build

lint:
	swiftlint lint Sources Tests

lint-autocorrect:
	swiftlint --fix --format Sources Tests

test-SPM-integration:
	(sh ./Script/test-SPM.sh)
