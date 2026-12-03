#!/bin/bash

# Swift 6 checks for AEPTestUtils.
#   build:    compiles the AEPTestUtils sources in Swift 6 language mode. Package.swift stays on tools 5.10
#             (minimum toolchain), so the sources are copied into a temporary Swift 6 package.
#   consumer: builds a Swift 6 test target that uses AEPTestUtils from this checkout.
# AEPCore comes from the iOS 27 branch, which is Swift 6 ready.

set -e

MODE="$1"
CORE_BRANCH="${CORE_BRANCH:-ios-27}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$ROOT/build/swift6-$MODE"
DERIVED_DATA_PATH="$ROOT/build/swift6-$MODE-dd"

rm -rf "$WORK"
mkdir -p "$WORK"
cd "$WORK"

if [ "$MODE" = "build" ]; then
    mkdir -p Sources
    cp -R "$ROOT/Sources/AEPTestUtils" Sources/AEPTestUtils
    cat > Package.swift <<MANIFEST
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "AEPTestUtils",
    platforms: [.iOS(.v15), .tvOS(.v15)],
    products: [.library(name: "AEPTestUtils", targets: ["AEPTestUtils"])],
    dependencies: [
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", branch: "$CORE_BRANCH")
    ],
    targets: [
        .target(
            name: "AEPTestUtils",
            dependencies: [
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
                .product(name: "AEPServices", package: "aepsdk-core-ios")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)])
    ]
)
MANIFEST
    SCHEME=AEPTestUtils
elif [ "$MODE" = "consumer" ]; then
    mkdir -p Sources/Consumer Tests/ConsumerTests
    echo "public enum Consumer {}" > Sources/Consumer/Consumer.swift
    cat > Package.swift <<MANIFEST
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "Consumer",
    platforms: [.iOS(.v15), .tvOS(.v15)],
    products: [.library(name: "Consumer", targets: ["Consumer"])],
    dependencies: [
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", branch: "$CORE_BRANCH"),
        .package(name: "aepsdk-testutils-ios", path: "$ROOT")
    ],
    targets: [
        .target(name: "Consumer"),
        .testTarget(
            name: "ConsumerTests",
            dependencies: [
                "Consumer",
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
                .product(name: "AEPTestUtils", package: "aepsdk-testutils-ios")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)])
    ]
)
MANIFEST
    cat > Tests/ConsumerTests/ConsumerTests.swift <<'SOURCE'
import AEPCore
import AEPTestUtils
import XCTest

final class ConsumerTests: XCTestCase, AnyCodableAsserts {
    func testUtilitiesAreUsableFromSwift6() {
        let runtime = TestableExtensionRuntime()
        XCTAssertTrue(runtime.dispatchedEvents.isEmpty)
        assertEqual(expected: "{ \"key\": 1 }".toAnyCodable(), actual: "{ \"key\": 1 }".toAnyCodable())
    }
}
SOURCE
    SCHEME=Consumer
else
    echo "usage: $0 build|consumer"; exit 1
fi

for platform in "iOS Simulator" "tvOS Simulator"; do
    echo "############# Swift 6 $MODE: $platform ###############"
    xcodebuild build-for-testing -scheme $SCHEME -configuration Debug -destination "generic/platform=$platform" -derivedDataPath "$DERIVED_DATA_PATH"
done
