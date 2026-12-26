# Ficha

A 100% free, open-source, 100% native SwiftUI + WidgetKit app for iOS, iPadOS, and macOS that renders customizable home-screen and desktop widgets from declarative JSON specs.

## Features

- **Declarative JSON Widget Specs (`FichaCore`)**: Compose layouts with `vstack`, `hstack`, `zstack`, `spacer`, `divider`, `text`, `symbol`, `gauge`, `badge`, and `sparkline` nodes.
- **Native SwiftUI Modifiers**: `padding`, `background`, `foregroundHex`, `cornerRadius`, `frame`, `font`, `weight`, `design`, `lineLimit`, `opacity`, and `border`.
- **Template Engine**: `{{key.path}}` interpolation for JSON API responses plus built-in dynamic tokens (`{{date.time}}`, `{{date.day}}`, `{{date.short}}`, `{{date.weekday}}`, `{{date.iso}}`, etc.) and `{{key|fallback}}` defaults.
- **Live Customizer**: Edit JSON, accent color, widget family (`small` / `medium` / `large`), refresh interval, and test with sample JSON data in real time.
- **Shared Renderer**: `FichaNodeRenderer` lives in `FichaCore`, so the app preview and `FichaWidget` extension render 100% identically.
- **WidgetKit + AppIntents**: Pick any saved Ficha widget per home-screen widget instance using `WidgetConfigurationIntent` and `AppEntity`.

## Project Structure

- `Package.swift` — `FichaCore` Swift Package (models, template engine, validator, presets, store, data fetcher, SwiftUI renderer)
- `Sources/FichaCore/` — Core library shared between `FichaApp` and `FichaWidget`
- `Tests/FichaCoreTests/` — Unit tests for `FichaCore`
- `project.yml` — XcodeGen project specification
- `Apps/FichaApp/` — Native SwiftUI multiplatform app (Gallery, My Widgets, Editor/Customizer, Settings)
- `Apps/FichaWidget/` — WidgetKit extension with `AppIntentConfiguration`
- `docs/branding/` — App icon SVG and branding assets

## Building & Testing

### Run Swift Package tests
```bash
swift test
```

### Generate Xcode project & build
```bash
xcodegen generate
xcodebuild -project Ficha.xcodeproj -scheme FichaApp -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## License

MIT License — 100% free and open source.
