# Contributing to AEPTestUtils

The APIs exposed by `AEPTestUtils` are used by the test suites of every Adobe Experience Platform Mobile SDK. Treat them as public APIs: avoid breaking changes, and deprecate before removing.

## Source of truth

`AEPTestUtils` is developed and released only from this repository (`aepsdk-testutils-ios`). The `testutils-x.y.z` tags in `aepsdk-core-ios` and the `AEPTestUtils` CocoaPods pod are legacy and are no longer updated.

## Dependency rules

- `AEPTestUtils` depends on `AEPCore` and `AEPServices` from `aepsdk-core-ios`.
- No SDK `Package.swift` (including Core) may depend on `aepsdk-testutils-ios`. SDKs consume `AEPTestUtils` from a separate test project, which references the SDK itself locally (`..`) and every other package, including `aepsdk-testutils-ios`, by URL. Never commit a relative path to a sibling repository.
- Helpers that are specific to a single SDK's tests belong in that SDK's repository, not here.

## Versioning

- The major version of `AEPTestUtils` matches the major version of `AEPCore`, and its minimum `AEPCore` version is declared in `Package.swift`.
- Increment the minor version for new features and the patch version for fixes.
- When Core releases a new major version, release a matching `AEPTestUtils` major version at the same time, otherwise SDKs on the new Core major cannot resolve `AEPTestUtils`.

## Changes that depend on unreleased Core changes

Some helpers use Core internals through `@testable import`. When a Core change affects `AEPTestUtils`:

1. Update `AEPTestUtils` on a branch in this repository.
2. Validate it against the Core branch by dragging your local Core checkout (the folder must be named `aepsdk-core-ios`) into the open `AEPTestUtilsSPMTests` project. Do not commit that change.
3. Release `AEPTestUtils` after Core is released, raising the minimum `AEPCore` version in `Package.swift` if needed.

## Adding a source file

- Add the file under `Sources/AEPTestUtils/Core` if it depends on `AEPCore`, otherwise under `Sources/AEPTestUtils/Services`.
- Import every module you use explicitly (including `Foundation` and `XCTest`).
- Add unit tests under `Tests/AEPTestUtilsTests` where practical.
