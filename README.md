# Adobe Experience Platform test utilities

<!-- ## BETA

AEPTestUtils is currently in beta. Use of this code is by invitation only and not otherwise supported by Adobe. Please contact your Adobe Customer Success Manager to learn more.

By using the Beta, you hereby acknowledge that the Beta is provided "as is" without warranty of any kind. Adobe shall have no obligation to maintain, correct, update, change, modify or otherwise support the Beta. You are advised to use caution and not to rely in any way on the correct functioning or performance of such Beta and/or accompanying materials. -->

## About this project

The Experience Platform test utilities enables easily setting up test cases for Mobile SDKs by providing common functionality like event capture and assertions, mock network request/response, and resetting state.

## Requirements
- Xcode 16.0 (or newer)
- Swift 5.10 (or newer)
- iOS / tvOS 15.0 (or newer)

> [!IMPORTANT]
> `AEPTestUtils` is intended for **test targets only**. Never link it into an application or framework target.
> Several helpers use `@testable import AEPCore` / `@testable import AEPServices`, so `AEPCore` must be built with testability enabled (the default for the `Debug` configuration). Release builds of `AEPTestUtils` are not supported.

## Add test utilities to a test target

`AEPTestUtils` is distributed only via [Swift Package Manager](https://github.com/apple/swift-package-manager).

> [!WARNING]
> Do not add `aepsdk-testutils-ios` as a dependency of an SDK's `Package.swift`. `AEPTestUtils` depends on `AEPCore`, so depending on it from the Core package creates a cyclic package dependency, and depending on it from any other SDK package forces test code onto that SDK's consumers. Instead, reference it from a separate test project (for example, a test `.xcodeproj` that references the SDK package locally).

### Xcode project

From the Xcode menu select `File > Add Package Dependencies...`, enter `https://github.com/adobe/aepsdk-testutils-ios.git`, and add the `AEPTestUtils` product **only to test targets**.

### Package.swift (test-only package or test project)

```swift
dependencies: [
    .package(url: "https://github.com/adobe/aepsdk-core-ios.git", .upToNextMajor(from: "5.13.0")),
    .package(url: "https://github.com/adobe/aepsdk-testutils-ios.git", .upToNextMajor(from: "5.13.0"))
],
targets: [
    .testTarget(
        name: "YourTests",
        dependencies: [
            .product(name: "AEPCore", package: "aepsdk-core-ios"),
            .product(name: "AEPTestUtils", package: "aepsdk-testutils-ios")
        ]
    )
]
```

### Testing against a local or unreleased AEPCore

`AEPTestUtils` references `AEPCore` by URL. To build it against a local Core checkout instead, set `AEPCORE_LOCAL_PATH` to the absolute path of that checkout before resolving packages:

```bash
export AEPCORE_LOCAL_PATH=/path/to/aepsdk-core-ios
```

`Package.swift` then uses the local Core, so a project that also references that Core locally (such as Core's own test project) resolves a single `AEPCore` package. `aepsdk-core-ios` sets this variable automatically in its `Makefile` and CI. Without the variable, the released Core is used.

Xcode's local package override also works: add the local Core package to the project **from a folder named `aepsdk-core-ios`**. SwiftPM reports a "Conflicting identity" warning in that case.

### Version compatibility

The major version of `AEPTestUtils` always matches the major version of `AEPCore` it supports.

## Development

```bash
make setup-tools      # install git hooks
make build            # build for iOS and tvOS simulators
make test             # run the tests from the SPM test project on iOS and tvOS
make lint             # requires SwiftLint (brew install swiftlint)
make test-SPM-integration
```

### SPM test project

`TestApps/AEPTestUtilsSPMTests/AEPTestUtilsSPMTests.xcodeproj` runs the tests against this repository as a local package (`../..`) and resolves `AEPCore` / `AEPServices` by URL with the same requirement as `Package.swift`. No sibling checkout is needed, so it works the same locally and in CI.

Open the project, select the `AEPTestUtilsSPMTests` scheme and an iOS or tvOS simulator, and run the tests (⌘U).

To test against a local or unreleased Core, drag your local `aepsdk-core-ios` folder into the open project in Xcode (see [Testing against a local or unreleased AEPCore](#testing-against-a-local-or-unreleased-aepcore)). Do not commit that change.

> [!NOTE]
> If the repository lives in a privacy-protected folder (for example `~/Documents`), keep DerivedData outside of it (the `Makefile` uses `~/Library/Developer/Xcode/DerivedData`), otherwise the simulator cannot load the test bundle.

## Documentation
Find further documentation in the [Documentation](./Documentation/) folder.

## Related Projects

| Project                                                      | Description                                                  |
| ------------------------------------------------------------ | ------------------------------------------------------------ |
| [AEPCore Extensions](https://github.com/adobe/aepsdk-core-ios) | The AEPCore and AEPServices represent the foundation of the Adobe Experience Platform SDK. |
| [AEPEdge Extension](https://github.com/adobe/aepsdk-edge-ios) | The AEPEdge extension allows you to send data to the Adobe Experience Platform (AEP) from a mobile application. |
| [AEP SDK Sample App for iOS](https://github.com/adobe/aepsdk-sample-app-ios) | Contains iOS sample apps for the AEP SDK. Apps are provided for both Objective-C and Swift implementations. |
| [AEP SDK Sample App for Android](https://github.com/adobe/aepsdk-sample-app-android) | Contains Android sample app for the AEP SDK.                 |
## Contributing

Contributions are welcomed! Read the [Contributing Guide](./.github/CONTRIBUTING.md) for more information.

## Licensing

This project is licensed under the Apache V2 License. See [LICENSE](LICENSE) for more information.
