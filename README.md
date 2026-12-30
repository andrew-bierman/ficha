<p align="center">
  <img src="docs/branding/ficha-icon.svg" alt="Ficha" width="96" height="96" />
</p>

<h1 align="center">Ficha</h1>

<p align="center">
  Create custom Home Screen, Lock Screen, and Mac desktop widgets with a live visual studio, 100 built-in presets, and two-way JSON editing.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--or--later-18181b" alt="License: GPL-3.0-or-later" /></a>
</p>

## Showcase

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/hero-widgets-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/hero-widgets-light.png" />
    <img src="docs/screenshots/hero-widgets-dark.png" alt="Ficha Hero Widget Collage — Clocks, Weather Charts, Interactive Checklists, Progress Gauges, Watchlists & Lock Screen" width="100%" />
  </picture>
</p>

<table>
  <tr>
    <th align="center">100-Preset Gallery (iPhone)</th>
    <th align="center">Interactive Visual Builder (iPhone)</th>
  </tr>
  <tr>
    <td align="center" width="50%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/gallery-iphone-dark.png" />
        <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/gallery-iphone-light.png" />
        <img src="docs/screenshots/gallery-iphone-dark.png" alt="Ficha Preset Gallery on iPhone" width="320" />
      </picture>
    </td>
    <td align="center" width="50%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/builder-iphone-dark.png" />
        <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/builder-iphone-light.png" />
        <img src="docs/screenshots/builder-iphone-dark.png" alt="Ficha Interactive Visual Builder on iPhone" width="320" />
      </picture>
    </td>
  </tr>
</table>

<p align="center">
  <strong>iPhone Duo Split-View Studio</strong><br /><br />
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/duo-studio-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/duo-studio-light.png" />
    <img src="docs/screenshots/duo-studio-dark.png" alt="Ficha Split-View Studio on iPhone Duo" width="680" />
  </picture>
</p>

## Features

- **All WidgetKit Families (`WidgetFamilyKind`)**:
  - Home Screen & Desktop: `small`, `medium`, `large`, and `extraLarge` (iPadOS / macOS)
  - Lock Screen (iOS): `accessoryCircular`, `accessoryRectangular`, and `accessoryInline`
- **Adaptive Per-Family Layouts (`familyLayouts`)**: Provide optional per-family `WidgetNode` overrides on a single `WidgetDocument` so one widget adapts cleanly across Home Screen and Lock Screen sizes (falling back to `root`).
- **Declarative JSON Node Primitives (`WidgetNodeType`)**:
  - **Layout**: `vstack`, `hstack`, `zstack`, `grid` (`columns`, `spacing`), `spacer`, `divider`
  - **Content**: `text`, `liveDate` (native ticking `Text(date, style:)` for `timer`, `relative`, `offset`, `time`, `date`), `symbol` (SF Symbols), `image` (prefetched remote `imageURL` with `fit`/`fill`), `badge`, `shape` (`circle`, `capsule`, `roundedRectangle`, `rectangle`)
  - **Data Visualization**: `gauge`, `sparkline`, and SwiftUI `Charts` (`chart` with `bar`, `line`, `area`, `values`/`valuesKey`, `labels`/`labelsKey`, `showAxes`)
  - **Interactive WidgetKit Controls (`AppIntent`)**: `button` (`refresh`, `toggleState`, `incrementState`, `setState`, `webhook`) and `toggle` (`stateKey`, `label`, optional `webhookURL`) backed by `FichaActionIntent`, `FichaToggleIntent`, and `FichaStateStore`
- **Native SwiftUI & WidgetKit Modifiers**: `padding`, `background`, `foregroundHex`, `cornerRadius`, `frame` (`width`, `height`, `maxWidth`, `maxHeight`), `font` (point size or semantic text style), `weight`, `design`, `lineLimit`, `opacity`, `border`, and `accentable` (for StandBy / Lock Screen tinted rendering).
- **Template Engine & Multi-Entry Timelines**:
  - `{{key.path}}` and `{{key.path|fallback}}` interpolation for JSON API responses
  - Built-in date & countdown tokens: `{{date.time}}`, `{{date.time12}}`, `{{date.day}}`, `{{date.weekday}}`, `{{date.weekdayShort}}`, `{{date.short}}`, `{{date.month}}`, `{{date.year}}`, `{{date.iso}}`, `{{countdown.YYYY-MM-DD}}`
  - Last successful JSON and image responses are kept for up to 7 days and used when a refresh fails (but not when the server answers 401, 403, 404 or 410); `{{ficha.fetchedAt}}` and `{{ficha.stale}}` expose how fresh the data is
  - `entriesPath` to generate multi-entry `Timeline` schedules from an array in your JSON payload
  - `relevance` (`score`, `durationMinutes`) for Smart Stack `TimelineEntryRelevance`
  - `widgetURL` and per-node `url` deep links
- **100 Built-in Presets (`FichaPresets`) across 9 Categories**: Clocks & Time, Countdowns & Progress, Interactive Habits & Checklists, Quick Launchers & Smart Home, Developer & API Dashboards, Weather & Environment, Finance & Markets, Quotes/Notes/Photos, and Lock Screen & StandBy — searchable and filterable by category and widget family in `GalleryView`.
- **Interactive Visual + JSON Studio (`WidgetEditorView`)**: Pinned live multi-family preview canvas (with Light/Dark + backdrop switcher and node selection highlight), collapsible layer tree, 17-node component palette, document & context-aware node inspectors (with curated SF Symbol picker and template token menu), undo/redo (`Cmd+Z` / `Cmd+Shift+Z`), and lossless 2-way JSON sync.
- **Shared Renderer**: `FichaNodeRenderer` lives in `FichaCore`, so the in-app preview and `FichaWidget` extension render 100% identically.
- **WidgetKit + AppIntents**: Pick any saved Ficha widget per Home Screen, Lock Screen, or Desktop widget instance using `SelectFichaWidgetIntent` (`AppIntentConfiguration`).

## JSON Examples

### 1. Interactive Counter + Live Timer + `familyLayouts`

```json
{
  "name": "Focus & Hydration",
  "family": "small",
  "refreshMinutes": 30,
  "accentHex": "#38BDF8",
  "background": {
    "type": "gradient",
    "startHex": "#0F172A",
    "endHex": "#1E293B",
    "direction": "topLeadingToBottomTrailing"
  },
  "root": {
    "type": "vstack",
    "spacing": 8,
    "alignment": "leading",
    "modifiers": { "padding": 14 },
    "children": [
      {
        "type": "hstack",
        "children": [
          { "type": "text", "text": "Water", "modifiers": { "foregroundHex": "#94A3B8", "font": 13, "weight": "semibold" } },
          { "type": "spacer" },
          { "type": "liveDate", "targetDate": "2026-12-31T23:59:00Z", "dateStyle": "relative", "modifiers": { "foregroundHex": "#38BDF8", "font": 11 } }
        ]
      },
      { "type": "spacer" },
      { "type": "text", "text": "{{state.cups|0}} cups", "modifiers": { "foregroundHex": "#F8FAFC", "font": 26, "weight": "bold", "design": "rounded" } },
      {
        "type": "button",
        "label": "+1 Cup",
        "systemName": "drop.fill",
        "action": { "type": "incrementState", "stateKey": "cups", "delta": 1 },
        "modifiers": { "background": "#38BDF8", "foregroundHex": "#0F172A", "cornerRadius": 10, "padding": 8 }
      }
    ]
  },
  "familyLayouts": {
    "accessoryRectangular": {
      "type": "vstack",
      "alignment": "leading",
      "spacing": 2,
      "children": [
        { "type": "text", "text": "Hydration", "modifiers": { "font": "caption", "weight": "semibold" } },
        { "type": "text", "text": "{{state.cups|0}} cups today", "modifiers": { "font": "headline", "accentable": true } }
      ]
    }
  }
}
```

### 2. SwiftUI Chart + `entriesPath` + Smart Stack `relevance`

```json
{
  "name": "Weekly Metrics",
  "family": "medium",
  "refreshMinutes": 60,
  "accentHex": "#10B981",
  "background": { "type": "solid", "hex": "#111827" },
  "entriesPath": "timeline",
  "relevance": { "score": 0.85, "durationMinutes": 120 },
  "dataSource": {
    "sampleJSON": "{\"title\":\"Signups\",\"values\":[18,24,21,32,29,41,38],\"labels\":[\"M\",\"T\",\"W\",\"T\",\"F\",\"S\",\"S\"],\"timeline\":[{\"date\":\"2026-12-26T09:00:00Z\",\"title\":\"Morning Signups\"}]}"
  },
  "root": {
    "type": "vstack",
    "spacing": 8,
    "alignment": "leading",
    "modifiers": { "padding": 14 },
    "children": [
      { "type": "text", "text": "{{title}}", "modifiers": { "foregroundHex": "#F8FAFC", "font": 15, "weight": "semibold" } },
      { "type": "chart", "chartType": "bar", "valuesKey": "values", "labelsKey": "labels", "showAxes": true, "modifiers": { "foregroundHex": "#10B981" } }
    ]
  }
}
```

## Project Structure

- `Package.swift` — `FichaCore` Swift Package (models, template engine, validator, presets, store, state store, AppIntents, data fetcher, SwiftUI renderer)
- `Sources/FichaCore/` — Core library shared between `FichaApp` and `FichaWidget`
- `Tests/FichaCoreTests/` — Unit tests for `FichaCore`
- `project.yml` — XcodeGen project specification
- `Apps/FichaApp/` — Native SwiftUI multiplatform app (Gallery, My Widgets, Editor/Customizer, Settings)
- `Apps/FichaWidget/` — WidgetKit extension with `AppIntentConfiguration`
- `ci_scripts/` — Optional Xcode Cloud post-clone (XcodeGen) and pre-xcodebuild (iOS 27+ SDK) hooks
- `scripts/capture-screenshots.sh` — Reproducible slim-simulator screenshot & hero collage generator (`--ficha-screenshot-mode`)
- `docs/branding/` & `docs/screenshots/` — App icon SVG and Light/Dark showcase captures

## Building & Testing

### Run Swift Package tests
```bash
swift test
```

### Generate Xcode project & build
```bash
xcodegen generate
xcodebuild -project Ficha.xcodeproj -scheme FichaApp -destination 'platform=macOS' ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Ficha.xcodeproj -scheme FichaApp -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## Contributing & Security

- Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md).
- To report a security issue privately, see [SECURITY.md](SECURITY.md).

## License

[GPL-3.0-or-later](LICENSE). Derivative works and forks must stay free and open source under the same license.
