# Contributing to Ficha

Thank you for your interest in contributing to Ficha!

## Architecture

Ficha is split into two layers:

- **`FichaCore` (`Sources/FichaCore/`)**: A Swift package containing the declarative `WidgetDocument`/`WidgetNode` models, `FichaTemplateEngine`, `FichaValidator`, `FichaDataFetcher`, `FichaStateStore`, `FichaAppIntents`, `FichaPresets`, and `FichaNodeRenderer`. Both the main app and the WidgetKit extension render through `FichaNodeRenderer` so previews and home/lock-screen widgets stay identical.
- **`Apps/FichaApp/` & `Apps/FichaWidget/`**: The multiplatform SwiftUI app (iOS 17+ / macOS 14+) and WidgetKit extension configured via `project.yml` (XcodeGen).

## Local Development

1. Run the `FichaCore` unit test suite:
   ```bash
   swift test
   ```
2. Generate the Xcode project and build for macOS or iOS Simulator:
   ```bash
   brew install xcodegen
   xcodegen generate
   xcodebuild -project Ficha.xcodeproj -scheme FichaApp -destination 'platform=macOS' ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO build
   xcodebuild -project Ficha.xcodeproj -scheme FichaApp -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
   ```
3. Do not commit generated `.xcodeproj` files (they are gitignored). Update `project.yml` instead.

## Pull Requests

- Keep changes focused and add unit tests in `Tests/FichaCoreTests/` when adding or modifying `FichaCore` behavior.
- Ensure `swift test` and both `FichaApp` builds pass before opening a PR.
