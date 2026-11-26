#!/bin/bash

# Verifies that AEPTestUtils can be consumed by a test target through Swift Package Manager.
# AEPTestUtils uses `@testable import AEPCore/AEPServices`, so only Debug (testability enabled) builds are supported.

set -e # Any subsequent(*) commands which fail will cause the shell script to exit immediately

PROJECT_NAME=TestProject
DERIVED_DATA_PATH="${HOME}/Library/Developer/Xcode/DerivedData/AEPTestUtils-SPMIntegration"

# Clean up.
rm -rf $PROJECT_NAME
mkdir -p $PROJECT_NAME/Sources/$PROJECT_NAME $PROJECT_NAME/Tests/${PROJECT_NAME}Tests
cd $PROJECT_NAME

echo "// swift-tools-version:5.10
import PackageDescription
let package = Package(
    name: \"$PROJECT_NAME\",
    platforms: [.iOS(.v15), .tvOS(.v15)],
    products: [
        .library(name: \"$PROJECT_NAME\", targets: [\"$PROJECT_NAME\"])
    ],
    dependencies: [
        .package(name: \"aepsdk-testutils-ios\", path: \"../\")
    ],
    targets: [
        .target(name: \"$PROJECT_NAME\"),
        .testTarget(
            name: \"${PROJECT_NAME}Tests\",
            dependencies: [
                \"$PROJECT_NAME\",
                .product(name: \"AEPTestUtils\", package: \"aepsdk-testutils-ios\")
            ])
    ]
)
" > Package.swift

echo "public enum $PROJECT_NAME {}" > Sources/$PROJECT_NAME/$PROJECT_NAME.swift

echo "import AEPCore
import AEPTestUtils
import XCTest

final class SmokeTests: XCTestCase, AnyCodableAsserts {
    func testAEPTestUtilsIsUsable() {
        let runtime = TestableExtensionRuntime()
        XCTAssertTrue(runtime.dispatchedEvents.isEmpty)
        assertEqual(expected: \"{ \\\"key\\\": 1 }\".toAnyCodable(), actual: \"{ \\\"key\\\": 1 }\".toAnyCodable())
    }
}
" > Tests/${PROJECT_NAME}Tests/SmokeTests.swift

xcodebuild -resolvePackageDependencies -scheme $PROJECT_NAME

echo '############# Build for testing: iOS Simulator ###############'
xcodebuild build-for-testing -scheme $PROJECT_NAME -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath "$DERIVED_DATA_PATH"

echo '############# Build for testing: tvOS Simulator ###############'
xcodebuild build-for-testing -scheme $PROJECT_NAME -configuration Debug -destination 'generic/platform=tvOS Simulator' -derivedDataPath "$DERIVED_DATA_PATH"

echo '############# Build for testing: generic iOS device ###############'
xcodebuild build-for-testing -scheme $PROJECT_NAME -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath "$DERIVED_DATA_PATH"

# Clean up.
cd ../
rm -rf $PROJECT_NAME
