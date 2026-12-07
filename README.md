# Adobe Experience Platform - NotificationContent extension for iOS

[![Build](https://github.com/adobe/aepsdk-notificationcontent-ios/actions/workflows/build.yml/badge.svg)](https://github.com/adobe/aepsdk-notificationcontent-ios/actions/workflows/build.yml)
[![SPM](https://img.shields.io/github/v/release/adobe/aepsdk-notificationcontent-ios?label=SPM&logo=apple&logoColor=white&color=orange&sort=semver)](https://github.com/adobe/aepsdk-notificationcontent-ios/releases)

## About this project

AEPNotificationContent extension provides the capability to deliver predefined push notification templates to your application. This extension is compatible with push notifications originating from Adobe Campaign Classic.

For further information about Adobe SDKs, visit the [developer documentation](https://developer.adobe.com/client-sdks/documentation/).

## Requirements

- Xcode 15.3 (or newer)
- Swift 5.10 (or newer)

## Getting started

Check out the [documentation](./Documentation/README.md) to get started using this extension. The extension is distributed with Swift Package Manager and as an XCFramework.

## Development

The repository has no CocoaPods setup. Open the project that matches the task:

| Project | Contents |
| --- | --- |
| `Package.swift` | The `AEPNotificationContent` library |
| `TestApps/AEPNotificationContentSPMTests/AEPNotificationContentSPMTests.xcodeproj` | Unit tests against the local package |
| `TestApps/AEPNotificationContentTestApp.xcodeproj` | `DemoApp` with its content and service extensions, and the `UITestRunner` UI tests |
| `AEPNotificationContent.xcodeproj` | Framework target used only to build the release XCFramework |

Common `make` targets:

| Target | Runs |
| --- | --- |
| `make unit-test` | Unit tests on an iPhone 18 Pro iOS 27.0 simulator (override with `IOS_DEVICE_NAME` and `IOS_VERSION`) |
| `make ui-test` | UI tests of the notification templates in `DemoApp` |
| `make build-sample-apps` | Builds `DemoApp`, its extensions and the UI test bundle |
| `make archive` | Builds `build/AEPNotificationContent.xcframework` |
| `make test-SPM-integration` | Builds a consumer package that depends on this checkout |
| `make build-swift6`, `make test-swift6-consumer` | Builds the SDK and a consumer in Swift 6 language mode |
| `make lint`, `make check-test-setup` | SwiftLint and SwiftFormat checks, and the test setup guard |

### Kept until aepsdk-commons is fixed

The shared release workflow in aepsdk-commons still calls `make test-podspec`. The target is a no-op in this repository and can be removed once the shared workflow stops calling it.

## Contributing

Looking to contribute to this project? Please review our [contributing guidelines](./.github/CONTRIBUTING.md) prior to opening a pull request.

We look forward to working with you!

## Licensing

This project is licensed under the Apache V2 License. See [LICENSE](./LICENSE) for more information.
