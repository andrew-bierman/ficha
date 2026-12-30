# Ficha Declarative Widget JSON Schema

Every Ficha widget is represented as a self-contained JSON `WidgetDocument` validated by `FichaValidator`, audited for layout quality by `FichaLayoutAuditor`, and rendered identically in `FichaApp` and `FichaWidgetExtension` by `FichaDocumentView` and `FichaNodeRenderer`.

This document is the complete schema reference derived directly from `Sources/FichaCore/`.

---

## 1. Top-Level `WidgetDocument`

| Field | JSON Type | Required | Default on Decode | Description |
| :--- | :--- | :---: | :--- | :--- |
| `id` | `String` (UUID) | No | Auto-generated `UUID` | Unique document identifier used by `FichaStore` and WidgetKit configuration (`SelectFichaWidgetIntent`). |
| `name` | `String` | **Yes** | — | Non-empty display name shown in My Widgets, Gallery, and WidgetKit picker. |
| `family` | `WidgetFamilyKind` | No | `"small"` | Primary target widget size. |
| `refreshMinutes` | `Int` | No | `30` | Desired timeline reload interval in minutes (`5...1440`). |
| `accentHex` | `String` | No | `"#38BDF8"` | Default accent hex color (`#RGB`, `#RRGGBB`, or `#RRGGBBAA`). Overridden when `theme` is attached. |
| `background` | `WidgetBackground` | No | `{"type":"solid","hex":"#0F172A"}` | Document background specification. Overridden when `theme` is attached. |
| `theme` | `WidgetTheme` | No | `null` | Optional named style bundle merged as defaults across `root` and `familyLayouts`. |
| `dataSource` | `WidgetDataSource` | No | `null` | Remote HTTPS JSON endpoint, custom headers, and offline `sampleJSON`. |
| `root` | `WidgetNode` | **Yes** | — | Root declarative view node for `family` (and fallback for any family without a `familyLayouts` entry). |
| `familyLayouts` | `Object<WidgetFamilyKind, WidgetNode>` | No | `null` | Per-family layout overrides keyed by `WidgetFamilyKind` raw value (e.g. `"medium"`, `"accessoryCircular"`). |
| `widgetURL` | `String` | No | `null` | Deep link opened when tapping the widget (must satisfy `FichaURLPolicy.isAllowedLinkURL`). Ficha asks before opening a link that is not web, communication, a known Apple app, or a bare `scheme://`. |
| `entriesPath` | `String` | No | `null` | Dot/bracket key path to an array of JSON objects in the fetched payload used to generate multi-entry timelines (up to 48 entries). |
| `relevance` | `WidgetRelevance` | No | `null` | Smart Stack `TimelineEntryRelevance` hint (`score >= 0`, `durationMinutes >= 0`). |
| `updatedAt` | `String` (ISO-8601) | No | Current `Date` | Last modification timestamp encoded/decoded with `.iso8601`. |

### Supported Widget Families (`WidgetFamilyKind`)

| Raw Value | Display Name | Accessory (Lock Screen)? | Preview Size (pt) | Preview Corner Radius (pt) | Platforms |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `small` | Small | No | `170 × 170` | `22` | iOS, iPadOS, macOS |
| `medium` | Medium | No | `364 × 170` | `22` | iOS, iPadOS, macOS |
| `large` | Large | No | `364 × 364` | `22` | iOS, iPadOS, macOS |
| `extraLarge` | Extra Large | No | `715 × 364` | `22` | iPadOS, macOS |
| `accessoryCircular` | Lock Circular | Yes | `76 × 76` | `38` | iOS |
| `accessoryRectangular` | Lock Rectangular | Yes | `172 × 76` | `14` | iOS |
| `accessoryInline` | Lock Inline | Yes | `220 × 36` | `10` | iOS |

> **Adaptive resolution**: `document.resolvedRoot(for: targetFamily)` returns `familyLayouts?[targetFamily] ?? root`. A single `WidgetDocument` can therefore serve both Home Screen and Lock Screen sizes cleanly.

### Document Background (`WidgetBackground`)

| `type` | Fields Used | Behavior |
| :--- | :--- | :--- |
| `solid` | `hex` (default `"#0F172A"`) | Fills the widget canvas with an sRGB color. |
| `gradient` | `startHex` (default `"#0F172A"`), `endHex` (default `"#1E293B"`), `direction` (`"topToBottom"`, `"leadingToTrailing"`, or `"topLeadingToBottomTrailing"`, default `"topLeadingToBottomTrailing"`) | Renders a two-stop `LinearGradient`. |
| `system` | None | Renders `Color.clear`, deferring to WidgetKit's native system background. |
| `liquidGlass` | None | Applies `.glassEffect(.regular, in: RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous))` on iOS/macOS 26+, falling back to `.ultraThinMaterial` on earlier releases. |

Lock Screen accessory families (`isAccessory == true`) always render `Color.clear` regardless of `background.type`.

### Data Source (`WidgetDataSource`) & Relevance (`WidgetRelevance`)

```json
{
  "dataSource": {
    "url": "https://api.example.com/status.json",
    "headers": {
      "Accept": "application/json",
      "X-API-Key": "example-token"
    },
    "sampleJSON": "{\"service\":\"API\",\"uptime\":0.998,\"requests\":1420}"
  },
  "entriesPath": "hourly",
  "relevance": {
    "score": 80,
    "durationMinutes": 60
  }
}
```

- `dataSource.url`: Must use `https://` with a public host (no localhost, `.local`, `.internal`, private IPs, or embedded credentials).
- `dataSource.headers`: At most `10` headers; `Host`, `Content-Length`, `Connection`, and `Transfer-Encoding` are stripped.
- `dataSource.sampleJSON`: Up to `64 KB` UTF-8 JSON object string used offline for gallery previews, placeholders, builder previews, and network failure fallback.
- `relevance.score`: Finite number `>= 0`. `durationMinutes` defaults to `60` and is clamped at runtime to `0...10080` (7 days).

### Hex Color Format (`Color+Hex.swift`)

All color fields (`accentHex`, `background.hex`, `startHex`, `endHex`, `modifiers.background`, `modifiers.foregroundHex`, `border.hex`, `theme.foregroundHex`) accept strict sRGB hex strings:

- `#RGB` (3 hex digits, expanded per channel)
- `#RRGGBB` (6 hex digits)
- `#RRGGBBAA` (8 hex digits with alpha)

`FichaValidator` requires the leading `#` and rejects whitespace-embedded or non-ASCII characters.

---

## 2. Node Primitives (`WidgetNode` & `WidgetNodeType`)

Every `WidgetNode` shares these common properties:

| Property | Type | Default | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `String` | Auto UUID | Optional in JSON; assigned a fresh UUID on decode if omitted. |
| `type` | `WidgetNodeType` | **Required** | One of the 17 node types below. |
| `children` | `[WidgetNode]` | `null` | Supported on `vstack`, `hstack`, `zstack`, `grid`, and `button`. |
| `spacing` | `Double` | `null` | Stack/grid spacing or `spacer` minimum length (`0...200`, clamped at render time). |
| `alignment` | `WidgetAlignment` | Type-specific | `"leading"`, `"center"`, `"trailing"`, `"top"`, `"bottom"`. |
| `url` | `String` | `null` | Wraps the rendered node in a SwiftUI `Link(destination:)` when allowed by `FichaURLPolicy.isAllowedLinkURL`. |
| `modifiers` | `WidgetNodeModifiers` | `null` | Styling, typography, framing, surface, border, and WidgetKit accent modifiers. |

`WidgetAlignment` maps contextually per node:
- **Horizontal (`vstack`, `grid`, `text`, `liveDate`)**: `leading -> .leading`, `trailing -> .trailing`, others -> `.center`.
- **Vertical (`hstack`)**: `top -> .top`, `bottom -> .bottom`, others -> `.center`.
- **2D (`zstack`)**: maps 1:1 to SwiftUI `Alignment` (`.leading`, `.trailing`, `.top`, `.bottom`, `.center`).

### Layout Primitives (6)

| `type` | Key Properties | Rendering Behavior & Defaults |
| :--- | :--- | :--- |
| `vstack` | `children`, `spacing`, `alignment` | Vertical `VStack`. Default horizontal alignment: `.center`. |
| `hstack` | `children`, `spacing`, `alignment` | Horizontal `HStack`. Default vertical alignment: `.center`. |
| `zstack` | `children`, `alignment` | Overlapping `ZStack`. Default alignment: `.center`. |
| `grid` | `children`, `columns`, `spacing`, `alignment` | Flexible `LazyVGrid`. `columns` defaults to `2` and is clamped to `1...12` (`FichaValidator.maxGridColumns`). `spacing` defaults to `8`. |
| `spacer` | `spacing` | SwiftUI `Spacer(minLength:)` with `spacing` clamped to `0...200`. |
| `divider` | — | SwiftUI `Divider()` tinted with `Color.white.opacity(0.14)`. |

### Content Primitives (6)

| `type` | Key Properties | Templated Fields | Rendering Behavior & Defaults |
| :--- | :--- | :--- | :--- |
| `text` | `text`, `alignment` | `text` | Renders `Text(rendered)` with `.multilineTextAlignment` defaulting to `.leading`. |
| `liveDate` | `targetDate`, `dateStyle`, `alignment` | `targetDate` | Native WidgetKit-ticking `Text(target, style:)`. `dateStyle`: `"timer"` (default), `"relative"`, `"offset"`, `"time"`, `"date"`. Falls back to `now` if `targetDate` is absent or unparseable. |
| `symbol` | `systemName`, `label` | `label` | Renders `Image(systemName:)` (default `"sparkles"`). Sets `.accessibilityLabel(label)` and hides from VoiceOver when `label` is empty. |
| `image` | `imageURL`, `contentMode`, `systemName`, `label` | `imageURL`, `label` | Renders prefetched `Data` from `FichaDataFetcher` (`UIImage`/`NSImage`) scaled with `contentMode` (`"fit"` default or `"fill"`). Falls back to SF Symbol `systemName` (default `"photo"`) when image data is unavailable. |
| `badge` | `text`, `systemName` | `text` | Compact `HStack(spacing: 4)` with optional leading SF Symbol + `Text(node.text)`. **Important**: always set `text`, not `label` — `FichaNodeRenderer` renders `node.text`. |
| `shape` | `shapeKind`, `cornerRadius` | — | Filled vector primitive (`"circle"`, `"capsule"`, `"roundedRectangle"` default, `"rectangle"`). Fill uses `modifiers.foregroundHex ?? accentHex`. Continuous corner radius falls back from `node.cornerRadius` -> `modifiers.cornerRadius` -> `8`. |

### Data Visualization Primitives (3)

| `type` | Key Properties | Templated / Key-Path Fields | Rendering Behavior & Defaults |
| :--- | :--- | :--- | :--- |
| `gauge` | `gaugeStyle`, `value`, `valueTemplate`, `minValue`, `maxValue`, `label` | `valueTemplate`, `label` | Evaluates `valueTemplate` first (parsed as `Double`), else `value` (default `0`), clamped to `[minValue ?? 0, max(maxValue ?? 1, minVal + 0.0001)]`. Tint uses `modifiers.foregroundHex ?? accentHex`. Styles: `"linear"` (default `ProgressView` with optional label + monospaced percentage header), `"circular"` (`.accessoryCircular`), `"circularCapacity"` (`.accessoryCircularCapacity`). Exposes combined VoiceOver label and `"<N> percent"` value. |
| `sparkline` | `values`, `valuesKey` | `valuesKey` (key path) | `FichaSparklineView` custom `Path` stroke (`2.2pt`, rounded caps/joins) over a vertical tint gradient (`0.35 -> 0.0` opacity). Resolves `valuesKey` first, then `values`, else fallback `[0.2, 0.5, 0.4, 0.8, 0.6, 0.9]`. VoiceOver summarizes rising/falling/flat trend. |
| `chart` | `chartType`, `values`, `valuesKey`, `labels`, `labelsKey`, `showAxes` | `valuesKey`, `labelsKey` (key paths) | Native SwiftUI Charts (`FichaChartView`). `chartType`: `"bar"` (default, gradient fill + 4pt corner radius), `"line"` (Catmull-Rom 2.5pt stroke), `"area"` (Catmull-Rom gradient fill + line stroke). `showAxes` defaults to `false`. Uses unique point indices on the X-axis while rendering human-readable `labels` so duplicate labels (e.g., two `"M"` weekdays) never merge or stack. |

### Interactive Primitives (2)

| `type` | Key Properties | Templated Fields | Rendering Behavior & Defaults |
| :--- | :--- | :--- | :--- |
| `button` | `action`, `stateKey`, `children`, `spacing`, `label`, `text`, `systemName` | `label`, `text` | Renders `Button(intent: FichaActionIntent(...))` with `.buttonStyle(.plain)`. Defaults to `action.type = "refresh"` when `action` is omitted. If `children` is non-empty, renders them in an `HStack(spacing: node.spacing ?? 6)`. Otherwise renders optional `systemName` + `label ?? text ?? "Action"`. **Icon-only buttons**: pass `"label": ""` explicitly to suppress the `"Action"` fallback. |
| `toggle` | `stateKey`, `action`, `value`, `label`, `text`, `systemName` | `label`, `text` | Renders `Toggle(isOn:intent: FichaToggleIntent(...))`. Reads key `node.stateKey ?? node.action?.stateKey ?? "default"` from `FichaStateStore.shared`. `defaultOn` is `(node.value ?? 0) != 0`. Supports optional `action.webhookURL` to POST state changes. |

---

## 3. Node Modifiers (`WidgetNodeModifiers`)

Every node accepts an optional `modifiers` object. All numeric properties are validated by `FichaValidator` and defensively clamped at render time inside `FichaNodeModifierApplier`.

| Field | JSON Type | Valid / Clamped Range | Default / Behavior |
| :--- | :--- | :--- | :--- |
| `font` | `Double` or `String` | `1...200` pt or text style name | Point size (e.g. `28`) OR semantic text style: `"largeTitle"`, `"title"`, `"title2"`, `"title3"`, `"headline"`, `"subheadline"`, `"callout"`, `"body"`, `"footnote"`, `"caption"`, `"caption2"` (unknown names fall back to `.body`). If `font` is omitted while `weight` or `design` is set, defaults to `14pt` system font. |
| `weight` | `WidgetFontWeight` | 9 cases | `"ultraLight"`, `"thin"`, `"light"`, `"regular"`, `"medium"`, `"semibold"`, `"bold"`, `"heavy"`, `"black"`. |
| `design` | `WidgetFontDesign` | 4 cases | `"default"`, `"rounded"`, `"monospaced"`, `"serif"`. |
| `monospacedDigit` | `Bool` | — | When `true`, applies `.monospacedDigit()` for jitter-free clocks, counters, and metrics. |
| `foregroundHex` | `String` (hex) | `#RGB` / `#RRGGBB` / `#RRGGBBAA` | Applied only when present; omitting inherits parent `.foregroundStyle` (e.g., root or theme foreground). |
| `lineLimit` | `Int` | `0...20` (`> 0` applied, clamped `<= 20`) | Constrains maximum rendered text lines (`0` or `null` = unlimited). |
| `padding` | `Double` | `0...200` | Uniform SwiftUI `.padding(_:)`. |
| `frame` | `WidgetFrame` | `width`/`height`: `0...2000`; `maxWidth`/`maxHeight`: `"infinity"` or numeric string | `{ "width": 64, "height": 64, "maxWidth": "infinity", "maxHeight": "infinity" }`. |
| `background` | `String` (hex) | `#RGB` / `#RRGGBB` / `#RRGGBBAA` | Solid background color. Suppressed when `surface` is set. Automatically attenuated to `18%` opacity in WidgetKit accented/tinted rendering modes (`widgetRenderingMode != .fullColor`). |
| `surface` | `WidgetNodeSurface` | `"liquidGlass"` | Applies `.glassEffect(.regular, in: RoundedRectangle(cornerRadius:style:.continuous))` on iOS/macOS 26+, falling back to `.ultraThinMaterial`. |
| `cornerRadius` | `Double` | `0...200` | Continuous rounded-rectangle clip radius applied after background/surface. |
| `border` | `WidgetBorder` | `hex` (required), `width`: `0...50` (default `1`), `cornerRadius`: `0...200` (default `modifiers.cornerRadius ?? 8`) | Continuous rounded-rectangle stroke overlay. |
| `opacity` | `Double` | `0...1` | View opacity (default `1`). |
| `accentable` | `Bool` | — | Explicitly enables or disables `.widgetAccentable()` for Lock Screen, StandBy, and tinted Home Screen modes. |

### Modifier Application Order

`FichaNodeModifierApplier` applies modifiers in this exact SwiftUI pipeline order:

```text
coreView
  → .font(...)
  → .monospacedDigit()            [if monospacedDigit == true]
  → .foregroundStyle(...)         [if foregroundHex != nil]
  → .lineLimit(...)               [if lineLimit > 0]
  → .padding(...)
  → .frame(width:height:)
  → .frame(maxWidth:maxHeight:)
  → .background(...)              [if surface == nil && background != nil]
  → FichaNodeSurfaceModifier      [if surface == .liquidGlass]
  → .clipShape(RoundedRectangle(cornerRadius, .continuous))
  → .overlay(border stroke)
  → .opacity(...)
  → .widgetAccentable()           [if accentable ?? defaultAccentable]
  → Link(destination:)            [if node.url is allowed]
  → FichaNodeSelectionOverlay     [builder highlight only]
```

### Automatic Hero Accenting (`defaultAccentable`)

When `modifiers.accentable` is `nil`, `FichaNodeRenderer.isHeroAccentableNode(_:)` automatically enables `.widgetAccentable()` on:
- `gauge`, `sparkline`, `chart`, `symbol`, `badge`, `liveDate`
- `text` nodes with an explicit numeric point size `>= 24`

Set `"accentable": false` to opt a hero element out of tinted accenting, or `"accentable": true` to opt secondary text/shapes in.

---

## 4. Template Engine (`{{...}}`)

`FichaTemplateEngine` evaluates double-brace tokens in string fields (`text`, `label`, `valueTemplate`, `targetDate`, `imageURL`).

### Syntax & Fallbacks

- `{{key.path}}` — Resolves a scalar value from the widget's JSON payload. Missing keys, `null`, non-finite numbers, arrays, and objects fall back to `"—"` (em dash) so raw `<null>` or Swift debug descriptions never leak into UI.
- `{{key.path|fallback}}` — Uses the trimmed text after the first `|` when the key is missing or non-scalar (e.g., `{{state.cups|0}}`, `{{user.name|Guest}}`).
- **Key-path navigation**: Supports dot notation and bracket array indexing interchangeably: `items[0].title`, `items.0.title`, `metrics.hourly[2]`.
- Unclosed `{{` sequences are preserved verbatim.

### Built-In Date, Time & Progress Tokens

All `{{date.*}}` tokens evaluate against the timeline entry's `now` date using local time (`TimeZone.current`), POSIX locale (`en_US_POSIX`), and the Gregorian calendar.

| Token | Format / Formula | Example Output |
| :--- | :--- | :--- |
| `{{date.time}}` | `HH:mm` (24-hour) | `09:41` |
| `{{date.time12}}` | `h:mm a` (12-hour) | `9:41 AM` |
| `{{date.day}}` | `d` | `28` |
| `{{date.weekday}}` | `EEEE` | `Monday` |
| `{{date.weekdayShort}}` | `EEE` | `Mon` |
| `{{date.short}}` | `MMM d` | `Dec 28` |
| `{{date.month}}` | `MMMM` | `December` |
| `{{date.year}}` | `yyyy` | `2026` |
| `{{date.iso}}` | `yyyy-MM-dd` | `2026-12-28` |
| `{{date.dayProgress}}` | Elapsed fraction of today (`0...1`) | `0.4035` |
| `{{date.monthProgress}}` | Elapsed fraction of current month (`0...1`) | `0.884` |
| `{{date.yearProgress}}` | Elapsed fraction of current year (`0...1`) | `0.9901` |

Progress tokens format as compact locale-independent decimals (up to 4 fractional digits with trailing zeros stripped, e.g. `0.5`, `1`) so they work directly in `gauge.valueTemplate` (`"valueTemplate": "{{date.yearProgress}}"`, `"minValue": 0`, `"maxValue": 1`).

### Countdown & Interactive State Tokens

| Token Pattern | Resolution | Example |
| :--- | :--- | :--- |
| `{{countdown.YYYY-MM-DD}}` | Signed integer days from local start-of-day(`now`) to start-of-day(`target`). Returns `"0"` on the target day and negative values after it. | `{{countdown.2026-12-31}}` -> `"3"` |
| `{{state.<key>}}` | Reads `<key>` from `FichaStateStore.shared` merged into `payload["state"]`. Always pair with a fallback for initial state. | `{{state.water_cups\|0}}` -> `"6"` |

### Typed Resolution Helpers

| Node Field(s) | Engine Method | Parsing Rules |
| :--- | :--- | :--- |
| `gauge.valueTemplate` | `resolveDouble(template:data:now:)` | Renders template and parses finite `Double`. |
| `sparkline.valuesKey`, `chart.valuesKey` | `resolveDoubleArray(keyPath:data:)` | Resolves JSON array up to `maxSeriesPoints = 500`; accepts finite numbers and numeric strings, skipping `null`, booleans, and non-finite items. |
| `chart.labelsKey` | `resolveStringArray(keyPath:data:)` | Resolves JSON array up to `500` items, stringifying scalars. |
| `liveDate.targetDate`, `entriesPath[*].date` | `resolveDate(_:data:now:)` | Renders template, then accepts Unix epoch seconds, epoch milliseconds (numeric values `> 1_000_000_000_000`), ISO-8601 (with or without fractional seconds), `yyyy-MM-dd HH:mm:ss`, `yyyy-MM-dd HH:mm`, or `yyyy-MM-dd`. |

### Multi-Entry Timelines (`entriesPath`)

When `document.entriesPath` resolves to an array of JSON objects (`[[String: Any]]`), `resolveTimelineEntries` generates up to `48` timeline entries:
- Each item's keys merge over the top-level payload so shared metadata remains accessible.
- Each item's optional `"date"` field (string or epoch number) schedules its entry; items without `"date"` advance by `max(5, document.refreshMinutes)` minutes per index.
- Entries are stably sorted by date, and if all entries lie in the future, the first entry's payload is also emitted at `now`.

---

## 5. Interactive Actions & Shared State (`AppIntent`)

Interactive `button` and `toggle` nodes run natively inside WidgetKit via `FichaActionIntent` and `FichaToggleIntent` without launching `FichaApp`, then call `WidgetCenter.shared.reloadAllTimelines()`.

### `WidgetNodeAction` Schema

| Field | Type | Used By | Description |
| :--- | :--- | :--- | :--- |
| `type` | `WidgetActionKind` | All actions | `"refresh"`, `"toggleState"`, `"incrementState"`, `"setState"`, or `"webhook"`. |
| `stateKey` | `String` | `toggleState`, `incrementState`, `setState` | Target key in `FichaStateStore`. Falls back to `node.stateKey`. |
| `delta` | `Double` | `incrementState` | Amount added to numeric counter (default `1`; negative values decrement). |
| `value` | `String` | `setState`, `webhook` | String stored by `setState`, or UTF-8 request body sent by `webhook`. |
| `webhookURL` | `String` | `webhook`, `toggle` | HTTPS public-host URL requested via `FichaNetwork.sendWebhook`. |
| `method` | `String` | `webhook` | `"POST"` (default) or `"GET"`. |

### Action Semantics

| `WidgetActionKind` | Execution in `FichaActionIntent` |
| :--- | :--- |
| `refresh` | Triggers `WidgetCenter.shared.reloadAllTimelines()` without mutating state. |
| `toggleState` | Calls `FichaStateStore.shared.toggleBool(forKey:)` and reloads timelines. |
| `incrementState` | Calls `FichaStateStore.shared.incrementDouble(forKey:by: delta ?? 1)` and reloads timelines. |
| `setState` | Calls `FichaStateStore.shared.setString(value ?? "", forKey:)` and reloads timelines. |
| `webhook` | Sends best-effort HTTPS `GET` or `POST` request (`Content-Type: application/json` if body parses as JSON, else `text/plain; charset=utf-8`; body capped at `8,192` bytes, response capped at `64,000` bytes). A failed webhook never blocks the timeline reload. |

### `toggle` Node & `FichaToggleIntent`

Flipping a `toggle` calls `FichaStateStore.shared.toggleBool(forKey: stateKey, defaultValue: defaultOn)` where `defaultOn` is `(node.value ?? 0) != 0`. If `action.webhookURL` is set, `FichaToggleIntent` additionally sends a best-effort HTTPS `POST` with JSON body:

```json
{"key": "my_toggle", "value": true}
```

### `FichaStateStore` Bounds & Key Rules

| Constraint | Constant / Rule | Behavior |
| :--- | :--- | :--- |
| Key characters | `[A-Za-z0-9_-]` | Dots `.` are rejected because `.` separates `{{state.<key>}}` path segments. |
| Max key length | `maxKeyLength = 64` | Keys longer than 64 UTF-8 bytes are rejected. |
| Max distinct keys | `maxKeyCount = 64` | New keys beyond 64 are ignored (existing keys remain updatable). |
| Max string value | `maxStringLength = 512` | Longer strings are truncated to 512 characters. |
| Numeric clamp | `maxMagnitude = 1e12` | Counters clamp to `[-1e12, +1e12]`; non-finite deltas are ignored. |
| Display formatting | Whole-number `Int` normalization | `allValues()` converts exact integer `Double`s to `Int` so `{{state.cups}}` renders `"6"` instead of `"6.0"`. |

---

## 6. Themes (`WidgetTheme` & All 24 Built-In `FichaThemes`)

A `WidgetTheme` is a reusable style bundle attachable to any `WidgetDocument` (and persisted as custom themes in `FichaThemeStore`).

### `WidgetTheme` Schema

| Field | Type | Required | Default |
| :--- | :--- | :---: | :--- |
| `id` | `UUID` | No | Auto UUID |
| `name` | `String` | **Yes** | — |
| `background` | `WidgetBackground` | No | `solid("#0F172A")` |
| `accentHex` | `String` | No | `"#38BDF8"` |
| `foregroundHex` | `String` | No | `null` |
| `fontDesign` | `WidgetFontDesign` | No | `null` |
| `fontWeight` | `WidgetFontWeight` | No | `null` |
| `cornerRadius` | `Double` | No | `null` (`0...200`) |
| `border` | `WidgetBorder` | No | `null` |
| `spacing` | `Double` | No | `null` (`0...200`) |

### Built-In Theme Catalog (`FichaThemes.all` — 24 Themes)

| # | Name | UUID | Background | Accent | Foreground | Font Design / Weight | Radius | Border / Spacing |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 1 | **Midnight Slate** | `10000000-0000-0000-0000-000000000001` | Solid `#0F172A` | `#38BDF8` | `#F8FAFC` | `default` / `medium` | `16` | — |
| 2 | **Liquid Glass** | `10000000-0000-0000-0000-000000000002` | `liquidGlass` | `#38BDF8` | `#FFFFFF` | `rounded` / `medium` | `20` | — |
| 3 | **Sunset Coral** | `10000000-0000-0000-0000-000000000003` | Gradient `#FB7185 → #F59E0B` (`topLeadingToBottomTrailing`) | `#FEF08A` | `#FFFBEB` | `rounded` / `semibold` | `18` | — |
| 4 | **Forest Moss** | `10000000-0000-0000-0000-000000000004` | Gradient `#064E3B → #0F766E` (`topToBottom`) | `#34D399` | `#ECFDF5` | `default` / `regular` | `16` | — |
| 5 | **Paper Light** | `10000000-0000-0000-0000-000000000005` | Solid `#F8FAFC` | `#2563EB` | `#0F172A` | `serif` / `regular` | `14` | Border `#CBD5E1` (1pt, r14) |
| 6 | **Terminal Mono** | `10000000-0000-0000-0000-000000000006` | Solid `#09090B` | `#22C55E` | `#4ADE80` | `monospaced` / `medium` | `10` | Border `#22C55E` (1pt, r10), spacing `6` |
| 7 | **Lavender Dusk** | `10000000-0000-0000-0000-000000000007` | Gradient `#312E81 → #6D28D9` (`topLeadingToBottomTrailing`) | `#C4B5FD` | `#F5F3FF` | `rounded` / `medium` | `18` | — |
| 8 | **Warm Sand** | `10000000-0000-0000-0000-000000000008` | Solid `#FEF3C7` | `#D97706` | `#451A03` | `rounded` / `medium` | `16` | — |
| 9 | **Crimson Pulse** | `10000000-0000-0000-0000-000000000009` | Gradient `#450A0A → #991B1B` (`topToBottom`) | `#FCA5A5` | `#FEF2F2` | `default` / `semibold` | `16` | — |
| 10 | **Nordic Ice** | `10000000-0000-0000-0000-000000000010` | Gradient `#E0F2FE → #BAE6FD` (`topLeadingToBottomTrailing`) | `#0284C7` | `#0C4A6E` | `default` / `medium` | `18` | — |
| 11 | **Aurora Glass** | `10000000-0000-0000-0000-000000000011` | `liquidGlass` | `#2DD4BF` | `#F0FDFA` | `rounded` / `semibold` | `22` | — |
| 12 | **Amber Glass** | `10000000-0000-0000-0000-000000000012` | `liquidGlass` | `#F59E0B` | `#FFFBEB` | `rounded` / `semibold` | `22` | — |
| 13 | **Rose Quartz Glass** | `10000000-0000-0000-0000-000000000013` | `liquidGlass` | `#FB7185` | `#FFF1F2` | `rounded` / `medium` | `22` | — |
| 14 | **Obsidian Mono Glass** | `10000000-0000-0000-0000-000000000014` | `liquidGlass` | `#E2E8F0` | `#F8FAFC` | `monospaced` / `medium` | `18` | — |
| 15 | **Swiss Editorial** | `10000000-0000-0000-0000-000000000015` | Solid `#FAFAFA` | `#DC2626` | `#09090B` | `serif` / `semibold` | `16` | Border `#E4E4E7` (1pt, r16) |
| 16 | **Clinical Calm** | `10000000-0000-0000-0000-000000000016` | Solid `#F4F6F8` | `#059669` | `#0F172A` | `rounded` / `medium` | `20` | Border `#E2E8F0` (1pt, r20) |
| 17 | **Emerald Glass** | `10000000-0000-0000-0000-000000000017` | `liquidGlass` | `#34D399` | `#ECFDF5` | `rounded` / `semibold` | `22` | — |
| 18 | **Cobalt Glass** | `10000000-0000-0000-0000-000000000018` | `liquidGlass` | `#60A5FA` | `#EFF6FF` | `rounded` / `semibold` | `22` | — |
| 19 | **Violet Prism Glass** | `10000000-0000-0000-0000-000000000019` | `liquidGlass` | `#C084FC` | `#FAF5FF` | `rounded` / `semibold` | `22` | — |
| 20 | **Frosted Alabaster Glass** | `10000000-0000-0000-0000-000000000020` | `liquidGlass` | `#0284C7` | `#0F172A` | `serif` / `medium` | `22` | — |
| 21 | **StandBy Crimson** | `10000000-0000-0000-0000-000000000021` | Gradient `#050507 → #1C0609` (`topToBottom`) | `#EF4444` | `#FCA5A5` | `rounded` / `bold` | `22` | — |
| 22 | **Solarized Dusk** | `10000000-0000-0000-0000-000000000022` | Gradient `#073642 → #002B36` (`topLeadingToBottomTrailing`) | `#2DD4BF` | `#FDF6E3` | `monospaced` / `medium` | `16` | — |
| 23 | **Botanical Sage** | `10000000-0000-0000-0000-000000000023` | Gradient `#ECFDF5 → #D1FAE5` (`topLeadingToBottomTrailing`) | `#047857` | `#064E3B` | `serif` / `medium` | `18` | Border `#A7F3D0` (1pt, r18) |
| 24 | **Monolith Carbon** | `10000000-0000-0000-0000-000000000024` | Gradient `#09090B → #18181B` (`topToBottom`) | `#A1A1AA` | `#FAFAFA` | `default` / `semibold` | `18` | Border `#27272A` (1pt, r18) |

### Theme Resolution Precedence (`WidgetThemeResolver`)

When `document.theme` is present, `WidgetThemeResolver.resolve(_:)` merges theme values in a single pass across `root` and every `familyLayouts` tree. **Explicit node properties and modifiers always win**:

1. **Document-level**: `background` and `accentHex` adopt `theme.background` and `theme.accentHex`.
2. **Container spacing**: `theme.spacing` applies to `vstack`, `hstack`, and `grid` nodes whose `spacing == nil`.
3. **Foreground color**: `theme.foregroundHex` applies to the **root node only** (`isRoot == true`) when `modifiers.foregroundHex == nil`; child nodes inherit it via SwiftUI `.foregroundStyle`.
4. **Typography**: `theme.fontDesign` and `theme.fontWeight` apply to text-bearing nodes (`text`, `liveDate`, `badge`, `button`, `toggle`) when unset on the node.
5. **Corner radius**: `theme.cornerRadius` applies to the root node and to any node declaring `background`, `surface`, or `border` when `modifiers.cornerRadius == nil`.
6. **Border**: `theme.border` applies to the **root node only** when `modifiers.border == nil`.

---

## 7. Validation (`FichaValidator`) & Layout Auditing (`FichaLayoutAuditor`)

Ficha enforces two complementary checks: **`FichaValidator`** rejects structurally invalid or unsafe specs before persistence, while **`FichaLayoutAuditor`** inspects geometry, typography, surface polish, and offline sample coverage across every declared widget family.

### Hard Schema Limits (`FichaValidator`)

| Limit Constant | Value | Scope |
| :--- | :--- | :--- |
| `maxInputBytes` | `262,144` (256 KB) | Raw JSON size in `validateJSON(_:)` |
| `maxSampleJSONBytes` | `65,536` (64 KB) | `dataSource.sampleJSON` UTF-8 size |
| `maxDepth` | `12` | Maximum nesting depth per tree (`root` and each `familyLayouts` entry) |
| `maxNodeCount` | `120` | Maximum total nodes per tree |
| `maxGridColumns` | `12` | Maximum `grid.columns` (`1...12`) |
| `maxSeriesValues` | `500` | Maximum items in `values` and `labels` |
| `FichaDataFetcher.maxHeaders` | `10` | Maximum entries in `dataSource.headers` |
| `refreshMinutes` | `5...1440` | Minimum 5 min, maximum 24 hours |

#### `FichaValidationError` Cases

| Error Case | Trigger |
| :--- | :--- |
| `emptyName` | Trimmed `document.name` or `theme.name` is empty. |
| `invalidJSON(String)` | Malformed JSON, missing required keys, or type mismatch. |
| `unknownNodeType(String)` | Unrecognized `type` value on a `WidgetNode`. |
| `invalidHexColor(String)` | Color fails `Color.isValidHex` (`#RGB`, `#RRGGBB`, `#RRGGBBAA`). |
| `maxDepthExceeded(depth:limit:)` | Tree nesting exceeds `12`. |
| `maxNodeCountExceeded(count:limit:)` | Tree node count exceeds `120`. |
| `invalidRefreshInterval(Int)` | `refreshMinutes` outside `5...1440`. |
| `invalidURL(String)` | Static `widgetURL` or `node.url` missing scheme or using blocked scheme (`javascript`, `data`, `file`, `blob`, `vbscript`, `about`). |
| `insecureURL(String)` | Non-templated `dataSource.url`, `imageURL`, or `action.webhookURL` is not `https://` or targets localhost/private network. |
| `invalidRelevance(String)` | Non-finite/negative `score` or negative `durationMinutes`. |
| `invalidGridColumns(Int)` | `grid.columns` outside `1...12`. |
| `inputTooLarge(bytes:limit:)` | Raw JSON exceeds 256 KB. |
| `invalidStateKey(String)` | `node.stateKey` or `action.stateKey` fails `[A-Za-z0-9_-]{1,64}`. |
| `valueOutOfRange(String)` | Non-finite or out-of-bounds numbers (`spacing`, `padding`, `cornerRadius` `0...200`; `opacity` `0...1`; `border.width` `0...50`; `frame.width/height` `0...2000`; `font` size `1...200`; `lineLimit` `0...20`; `maxValue <= minValue`; oversized `sampleJSON`/`headers`/`values`/`labels`). |

### Per-Family Sizing Policies (`FichaFamilySizingPolicy`)

`FichaLayoutAuditor` evaluates every document across its primary `family` plus every key in `familyLayouts` against these bounds:

| `WidgetFamilyKind` | Preview Size (pt) | Root Padding (pt) | Max Font Size (pt) | Max Grid Columns |
| :--- | :---: | :---: | :---: | :---: |
| `accessoryInline` | `220 × 36` | `0...4` | `16` | `2` |
| `accessoryCircular` | `76 × 76` | `0...4` | `24` | `2` |
| `accessoryRectangular` | `172 × 76` | `0...4` | `26` | `2` |
| `small` | `170 × 170` | `8...24` | `64` | `2` |
| `medium` | `364 × 170` | `8...24` | `56` | `4` |
| `large` | `364 × 364` | `8...28` | `72` | `4` |
| `extraLarge` | `715 × 364` | `8...32` | `128` | `6` |

### Layout Audit Rules (`FichaLayoutRule` — All 10 Rules)

| # | Rule | Severity | Trigger Condition | Remediation |
| :-: | :--- | :---: | :--- | :--- |
| 1 | `edgePadding` | `error` / `warning` | **Lock Screen (`isAccessory`)**: root `padding > maxRootPadding` (`4pt`) -> `error`. **Home Screen**: root `padding < minRootPadding` (`8pt`) unless root is a `zstack` with a direct child padded `>= minRootPadding` -> `error`; root `padding > maxRootPadding` -> `warning`. | Keep Lock Screen root padding `0...4pt` and Home Screen root padding within `[8, maxRootPadding]`. |
| 2 | `doubleRootPadding` | `warning` | Direct child stack (`vstack`/`hstack`/`zstack` at `path.count == 1`) applies `padding >= 12pt` inside a root with `padding >= 12pt` without its own `surface`, `background`, or `border`. | Remove redundant child padding or style the child as a distinct card/surface. |
| 3 | `frameOverflow` | `error` | Explicit `frame.width + ancestorPadding * 2 > previewSize.width + 0.5` or `frame.height + ancestorPadding * 2 > previewSize.height + 0.5`. | Reduce fixed `frame` dimensions or rely on flexible `maxWidth`/`maxHeight: "infinity"`. |
| 4 | `fontTooLarge` | `error` | Explicit numeric font size (`font: <number>`) exceeds `policy.maxFontSize` for that family. | Reduce point size or provide a family-specific override in `familyLayouts`. |
| 5 | `gridTooDense` | `error` | `grid.columns` exceeds `policy.maxGridColumns` for that family. | Lower column count (e.g., 2 columns on `small`, up to 4 on `medium`/`large`, up to 6 on `extraLarge`). |
| 6 | `badgeMissingText` | `warning` | `badge` node has empty/missing `text` (especially flagged when `label` was set by mistake). | Move the badge copy into `node.text`. |
| 7 | `gaugeInvalid` | `error` / `warning` | Missing explicit `gaugeStyle` -> `error`; `maxValue <= minValue` -> `error`; static `value` (when `valueTemplate == nil`) outside `[minValue, maxValue]` -> `warning`. | Always set `gaugeStyle` (`linear`, `circular`, or `circularCapacity`) and valid bounds/values. |
| 8 | `buttonAccidentalActionLabel` | `warning` | Leaf `button` (no `children`) sets `systemName` with both `label == nil` and `text == nil`, causing `FichaNodeRenderer` to display literal `"Action"`. | Set `"label": ""` for icon-only buttons or provide an explicit title. |
| 9 | `liquidGlassUnpaddedSurface` | `warning` | Node sets `modifiers.surface = "liquidGlass"` without both `padding > 0` and `cornerRadius > 0`. | Add positive `padding` and `cornerRadius` so glass pills are never cramped or square-clipped. |
| 10 | `unresolvedSampleToken` | `warning` | In a document with `dataSource.sampleJSON`, a `{{token}}` without a `\|fallback` (excluding `date.*`, `countdown.*`, `state.*`) fails to resolve against `sampleJSON` (with `entriesPath[0]` merged when configured). | Add the missing key to `sampleJSON` or supply a `\|fallback` value. |

---

## 8. Complete Multi-Family Liquid Glass Example

The following `WidgetDocument` combines a built-in Liquid Glass theme, `familyLayouts` (Medium Home Screen + Lock Screen Rectangular), `dataSource.sampleJSON`, `entriesPath`, `relevance`, circular capacity gauge, SwiftUI area chart, interactive increment button, and toggle switch—and passes both `FichaValidator` and `FichaLayoutAuditor` with zero errors or warnings:

```json
{
  "name": "Studio Hydration & Focus",
  "family": "medium",
  "refreshMinutes": 30,
  "accentHex": "#2DD4BF",
  "background": { "type": "liquidGlass" },
  "theme": {
    "id": "10000000-0000-0000-0000-000000000011",
    "name": "Aurora Glass",
    "background": { "type": "liquidGlass" },
    "accentHex": "#2DD4BF",
    "foregroundHex": "#F0FDFA",
    "fontDesign": "rounded",
    "fontWeight": "semibold",
    "cornerRadius": 22
  },
  "entriesPath": "briefings",
  "relevance": {
    "score": 75,
    "durationMinutes": 120
  },
  "widgetURL": "ficha://widget/studio-hydration",
  "dataSource": {
    "sampleJSON": "{\"targetCups\":8,\"adherence\":[6,7,8,7,8,6,8],\"days\":[\"M\",\"T\",\"W\",\"T\",\"F\",\"S\",\"S\"],\"briefings\":[{\"headline\":\"Morning Focus\",\"progress\":0.75}]}"
  },
  "root": {
    "type": "hstack",
    "spacing": 12,
    "alignment": "center",
    "modifiers": { "padding": 14 },
    "children": [
      {
        "type": "vstack",
        "spacing": 8,
        "alignment": "leading",
        "modifiers": {
          "surface": "liquidGlass",
          "padding": 10,
          "cornerRadius": 16,
          "frame": { "maxWidth": "infinity", "maxHeight": "infinity" }
        },
        "children": [
          {
            "type": "badge",
            "text": "{{headline|Focus}}",
            "systemName": "drop.fill",
            "modifiers": { "font": 11, "foregroundHex": "#2DD4BF" }
          },
          {
            "type": "hstack",
            "spacing": 10,
            "alignment": "center",
            "children": [
              {
                "type": "gauge",
                "gaugeStyle": "circularCapacity",
                "label": "Goal",
                "valueTemplate": "{{progress}}",
                "minValue": 0,
                "maxValue": 1,
                "modifiers": { "frame": { "width": 52, "height": 52 } }
              },
              {
                "type": "vstack",
                "spacing": 2,
                "alignment": "leading",
                "children": [
                  {
                    "type": "text",
                    "text": "{{state.cups|0}} / {{targetCups}}",
                    "modifiers": { "font": 20, "weight": "bold", "monospacedDigit": true }
                  },
                  {
                    "type": "text",
                    "text": "{{date.short}} · {{date.time}}",
                    "modifiers": { "font": 11, "foregroundHex": "#99F6E4", "monospacedDigit": true }
                  }
                ]
              }
            ]
          },
          {
            "type": "hstack",
            "spacing": 6,
            "children": [
              {
                "type": "button",
                "label": "+1 Cup",
                "systemName": "plus.circle.fill",
                "action": { "type": "incrementState", "stateKey": "cups", "delta": 1 },
                "modifiers": {
                  "background": "#2DD4BF",
                  "foregroundHex": "#042F2E",
                  "font": 11,
                  "weight": "bold",
                  "padding": 6,
                  "cornerRadius": 10
                }
              },
              {
                "type": "toggle",
                "label": "Remind",
                "stateKey": "water_reminder",
                "value": 1,
                "modifiers": { "font": 11 }
              }
            ]
          }
        ]
      },
      {
        "type": "vstack",
        "spacing": 6,
        "alignment": "leading",
        "modifiers": {
          "surface": "liquidGlass",
          "padding": 10,
          "cornerRadius": 16,
          "frame": { "maxWidth": "infinity", "maxHeight": "infinity" }
        },
        "children": [
          {
            "type": "text",
            "text": "7-Day Hydration",
            "modifiers": { "font": 12, "foregroundHex": "#CCFBF1" }
          },
          {
            "type": "chart",
            "chartType": "area",
            "valuesKey": "adherence",
            "labelsKey": "days",
            "showAxes": true,
            "modifiers": { "foregroundHex": "#2DD4BF" }
          }
        ]
      }
    ]
  },
  "familyLayouts": {
    "accessoryRectangular": {
      "type": "vstack",
      "spacing": 2,
      "alignment": "leading",
      "modifiers": { "padding": 2 },
      "children": [
        {
          "type": "badge",
          "text": "{{headline|Focus}}",
          "systemName": "drop.fill",
          "modifiers": { "font": "caption2", "accentable": true }
        },
        {
          "type": "text",
          "text": "{{state.cups|0}} of {{targetCups}} cups",
          "modifiers": { "font": "headline", "monospacedDigit": true }
        }
      ]
    }
  }
}
```
