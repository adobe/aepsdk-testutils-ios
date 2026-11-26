# AEPTestUtils is distributed via Swift Package Manager only.

SCHEME = AEPTestUtils
IOS_DESTINATION ?= platform=iOS Simulator,name=iPhone 17,OS=27.2
TVOS_DESTINATION ?= platform=tvOS Simulator,name=Apple TV 4K (3rd generation) (at 1080p)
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

unit-test-ios:
	rm -rf $(RESULTS_DIR)/ios.xcresult
	xcodebuild test -scheme $(SCHEME) -destination '$(IOS_DESTINATION)' -derivedDataPath $(DERIVED_DATA_PATH) -resultBundlePath $(RESULTS_DIR)/ios.xcresult -parallel-testing-enabled NO -enableCodeCoverage YES

unit-test-tvos:
	rm -rf $(RESULTS_DIR)/tvos.xcresult
	xcodebuild test -scheme $(SCHEME) -destination '$(TVOS_DESTINATION)' -derivedDataPath $(DERIVED_DATA_PATH) -resultBundlePath $(RESULTS_DIR)/tvos.xcresult -parallel-testing-enabled NO -enableCodeCoverage YES

test: unit-test-ios unit-test-tvos

lint:
	swiftlint lint Sources Tests

lint-autocorrect:
	swiftlint --fix --format Sources Tests

test-SPM-integration:
	(sh ./Script/test-SPM.sh)
