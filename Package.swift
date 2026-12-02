// swift-tools-version:5.10
/*
 Copyright 2023 Adobe. All rights reserved.
 This file is licensed to you under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License. You may obtain a copy
 of the License at http://www.apache.org/licenses/LICENSE-2.0
 Unless required by applicable law or agreed to in writing, software distributed under
 the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR REPRESENTATIONS
 OF ANY KIND, either express or implied. See the License for the specific language
 governing permissions and limitations under the License.
 */

import PackageDescription
import Foundation

// When AEPCORE_LOCAL_PATH is set (Core CI and local Core development), AEPTestUtils uses that
// Core checkout instead of the released one, so only one AEPCore package is resolved.
let coreDependency: Package.Dependency = {
    if let path = ProcessInfo.processInfo.environment["AEPCORE_LOCAL_PATH"], !path.isEmpty {
        return .package(name: "aepsdk-core-ios", path: path)
    }
    return .package(url: "https://github.com/adobe/aepsdk-core-ios.git", .upToNextMajor(from: "5.13.0"))
}()

// AEPTestUtils is intended to be linked into test targets only.
// Several helpers use `@testable import AEPCore/AEPServices`, so consumers must build
// AEPCore with testability enabled (the default for the Debug configuration).
let package = Package(
    name: "AEPTestUtils",
    platforms: [.iOS(.v15), .tvOS(.v15)],
    products: [
        .library(name: "AEPTestUtils", targets: ["AEPTestUtils"])
    ],
    dependencies: [
        coreDependency
    ],
    targets: [
        .target(
            name: "AEPTestUtils",
            dependencies: [
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
                .product(name: "AEPServices", package: "aepsdk-core-ios")
            ]
        )
    ]
)
