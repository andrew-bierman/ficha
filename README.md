# Forma

A 100% free, open-source, 100% native SwiftUI + WidgetKit app for iOS, iPadOS, and macOS that renders customizable home-screen and desktop widgets from declarative JSON specs.

## Features

- **Declarative JSON Widget Specs (`FormaCore`)**: Compose layouts with `vstack`, `hstack`, `zstack`, `spacer`, `divider`, `text`, `symbol`, `gauge`, `badge`, and `sparkline` nodes.
- **Native SwiftUI Modifiers**: `padding`, `background`, `foregroundHex`, `cornerRadius`, `frame`, `font`, `weight`, `design`, `lineLimit`, `opacity`, and `border`.
- **Template Engine**: `{{key.path}}` interpolation for JSON API responses plus built-in dynamic tokens (`{{date.time}}`, `{{date.day}}`, `{{date.short}}`, `{{date.weekday}}`, `{{date.iso}}`, etc.) and `{{key|fallback}}` defaults.
- **Live Customizer**: Edit JSON, accent color, widget family (`small` / `medium` / `large`), refresh interval, and test with sample JSON data in real time.
- **Shared Renderer**: `FormaNodeRenderer` lives in `FormaCore`, so the app preview and `FormaWidget` extension render 100% identically.
- **WidgetKit + AppIntents**: Pick any saved Forma widget per home-screen widget instance using `WidgetConfigurationIntent` and `AppEntity`.

## Project Structure

- `Package.swift` — `FormaCore` Swift Package (models, template engine, validator, presets, store, data fetcher, SwiftUI renderer)
- `Sources/FormaCore/` — Core library shared between `FormaApp` and `FormaWidget`
- `Tests/FormaCoreTests/` — Unit tests for `FormaCore`
- `project.yml` — XcodeGen project specification
- `Apps/FormaApp/` — Native SwiftUI multiplatform app (Gallery, My Widgets, Editor/Customizer, Settings)
- `Apps/FormaWidget/` — WidgetKit extension with `AppIntentConfiguration`
- `docs/branding/` — App icon SVG and branding assets

## Building & Testing

### Run Swift Package tests
```bash
swift test
```

### Generate Xcode project & build
```bash
xcodegen generate
xcodebuild -project Forma.xcodeproj -scheme FormaApp -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## License

MIT License — 100% free and open source.
