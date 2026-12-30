# Ficha Architecture

Ficha is a native SwiftUI and WidgetKit application for iOS, iPadOS, and macOS that renders declarative JSON widget specifications identically inside the host app and in live WidgetKit extensions.

This guide documents the module topology, App Group persistence model, WidgetKit timeline planner, network safety boundaries, Liquid Glass rendering stack, and iPhone Duo / large-display adaptations as implemented in `Sources/FichaCore/`, `Apps/FichaApp/`, and `Apps/FichaWidget/`.

---

## 1. System Overview & Module Graph

Ficha splits cleanly into a platform-neutral Swift Package (`FichaCore`) shared by two Apple app targets defined in `project.yml` (XcodeGen):

```mermaid
flowchart TB
    subgraph AppTargets["Xcode Targets (project.yml)"]
        App["FichaApp\n(iOS / iPadOS / macOS)\ncom.biermancollective.ficha.app"]
        Ext["FichaWidgetExtension\n(WidgetKit App Extension)\ncom.biermancollective.ficha.app.widget"]
    end

    subgraph SwiftPM["Swift Package (Package.swift)"]
        Core["FichaCore\n(iOS 17+ / macOS 14+)"]
        Tests["FichaCoreTests\n(17 Unit & Snapshot Suites)"]
    end

    subgraph Frameworks["Apple System Frameworks"]
        SwiftUI["SwiftUI + Charts"]
        WidgetKit["WidgetKit"]
        AppIntents["AppIntents"]
    end

    subgraph Shared["Shared App Group Container"]
        AG["UserDefaults Suite\ngroup.com.biermancollective.ficha.shared"]
    end

    App -->|embeds| Ext
    App --> Core
    Ext --> Core
    Tests --> Core

    Core --> SwiftUI
    Core --> AppIntents
    Core -.->|canImport| WidgetKit
    Ext --> WidgetKit
    Ext --> SwiftUI
    Ext --> AppIntents

    App <-->|read / write documents & themes| AG
    Ext <-->|read-only documents; read / write state| AG
```

### Target Breakdown

| Target | Location | Platform Floor | Role |
| :--- | :--- | :--- | :--- |
| **`FichaCore`** | `Sources/FichaCore/` | iOS 17.0 / macOS 14.0 | Shared models, template engine, validator, layout auditor, timeline planner, AppIntents, stores, hardened networking, 24 themes, 100 presets, builder state, and SwiftUI renderer. |
| **`FichaApp`** | `Apps/FichaApp/` | iOS 17.0 / macOS 14.0 | Multiplatform SwiftUI studio (`GalleryView`, `MyWidgetsView`, `WidgetEditorView`, `SettingsView`, inspectors, Liquid Glass chrome, and iPhone Duo navigation/toolbars). |
| **`FichaWidgetExtension`** | `Apps/FichaWidget/` | iOS 17.0 / macOS 14.0 | Thin WidgetKit extension (`AppIntentConfiguration`, `FichaTimelineProvider`, `SelectFichaWidgetIntent`) delegating all planning and rendering to `FichaCore`. |
| **`FichaCoreTests`** | `Tests/FichaCoreTests/` | macOS / iOS SwiftPM | Pure unit tests and collage/layout audit checks runnable via `swift test`. |

### `FichaCore` Subsystem Map

| Subsystem | Source Files | Responsibility |
| :--- | :--- | :--- |
| **Schema & Color** | `Models.swift`, `Color+Hex.swift` | `WidgetDocument`, `WidgetNode`, `WidgetNodeModifiers`, `WidgetTheme`, `WidgetFamilyKind`, `WidgetBackground`, and strict sRGB hex color parsing. |
| **Shared Renderer** | `FichaNodeRenderer.swift`, `FichaNodeModifiers.swift`, `FichaChartsViews.swift` | `FichaDocumentView`, `FichaDocumentBackgroundView`, recursive `FichaNodeRenderer`, `FichaNodeModifierApplier`, `FichaChartView` (Swift Charts), `FichaSparklineView`, and `FichaCircularGaugeView`. |
| **Templates & Planning** | `FichaTemplateEngine.swift`, `FichaTimelinePlanner.swift` | `{{...}}` interpolation, date/progress/countdown tokens, thread-safe `FormatterCache`, `entriesPath` expansion, Smart Stack relevance normalization, and WidgetKit timeline/entity resolution. |
| **Validation & Auditing** | `FichaValidator.swift`, `FichaLayoutAuditor.swift` | Hard structural/security validation (`FichaValidator`) and per-family geometry/typography/surface quality checks (`FichaLayoutAuditor`). |
| **Persistence & State** | `FichaStore.swift`, `FichaThemes.swift`, `FichaStateStore.swift`, `FichaAppIntents.swift` | App Group persistence for documents (`FichaStore`), built-in/custom themes (`FichaThemeStore`), interactive key-value state (`FichaStateStore`), and WidgetKit `AppIntent` actions. |
| **Data & Network Safety** | `FichaDataFetcher.swift`, `FichaNetwork.swift`, `FichaURLPolicy.swift` | Concurrent JSON + image prefetching, ephemeral byte-capped `URLSession`, SSRF/LAN blocking, and deep-link scheme filtering. |
| **Catalog & Tooling** | `FichaPresets.swift` + `FichaPresets+*.swift`, `WidgetBuilderState.swift`, `ScreenshotMode.swift`, `WidgetCollageView.swift` | 100 built-in presets across 9 categories (including 50 Liquid Glass widgets), undoable visual/JSON builder state, and deterministic screenshot rendering. |

### Build & CI Topology

- **`Package.swift`** (Swift 5.10) builds and tests `FichaCore` directly via `swift test` without requiring an Xcode project.
- **`project.yml`** is the XcodeGen source of truth for `Ficha.xcodeproj`, defining both `FichaApp` and `FichaWidgetExtension` with matching entitlements, `ENABLE_USER_SCRIPT_SANDBOXING: YES`, and macOS App Sandbox + Outgoing Network Connections enabled on both targets.
- **`ci_scripts/ci_post_clone.sh`** runs `xcodegen generate` in Xcode Cloud.
- **`ci_scripts/ci_pre_xcodebuild.sh`** guards iOS archive builds so they fail fast if the active `iPhoneOS` SDK major version is `< 27`, preventing `#if compiler(>=6.4)` / iOS 27+ Duo adaptations from being silently omitted in release archives.

---

## 2. App Group Sharing & Cross-Process Persistence

Both `Apps/FichaApp/FichaApp.entitlements` and `Apps/FichaWidget/FichaWidget.entitlements` declare the same App Group container:

```text
group.com.biermancollective.ficha.shared
```

All three persistence stores open `UserDefaults(suiteName: FichaStore.appGroupID)` and fall back to `UserDefaults.standard` in unsigned local builds or unit tests where the App Group container is absent. `FichaStore.isAppGroupAvailable` checks `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:)` and surfaces an explicit warning banner in `SettingsView` whenever shared storage is unreachable.

### Persistence Stores

| Store | Actor / Threading | Storage Key(s) | Ownership & Concurrency Model |
| :--- | :--- | :--- | :--- |
| **`FichaStore`** | `@MainActor @Observable` | `ficha.widget.documents.v1`<br>`ficha.widget.documents.v1.corrupt` | Host app reads & writes; WidgetKit extension instantiates `FichaStore(seedPresets: false)` read-only so it never writes or races first-launch seeding. |
| **`FichaThemeStore`** | `@MainActor @Observable` | `ficha.widget.themes.v1` | Host app reads & writes user-created `WidgetTheme` values; `allThemes` appends `customThemes` after the 24 built-in `FichaThemes.all`. |
| **`FichaStateStore`** | `@unchecked Sendable` (`NSLock`) | `ficha.state.<key>` | Mutated by `FichaActionIntent` and `FichaToggleIntent` in response to widget taps; read during `FichaDataFetcher.fetchData` and builder live previews. |

### Durability & Indexing Guarantees (`FichaStore`)

- **Lossy array decoding**: `loadDocuments()` decodes `[LossyDocument]` rather than `[WidgetDocument]`, so one malformed record never discards the rest of a user's saved widgets.
- **Corruption quarantine**: If the entire stored blob fails to decode as a JSON array, `FichaStore` copies the raw bytes into `ficha.widget.documents.v1.corrupt` (if no backup exists yet) before clearing in-memory documents.
- **O(1) lookup index**: `applyDocuments(_:)` maintains an `@ObservationIgnored` `documentsByID: [UUID: WidgetDocument]` dictionary alongside the ordered `documents` array so `document(id:)` executes in constant time.
- **One-time seeding**: `seedPresetsIfNeeded()` seeds `FichaPresets.all` (100 presets) only when `defaults.object(forKey: storageKey) == nil`. Deleting all widgets never triggers silent re-seeding; users can explicitly re-add missing presets via `restorePresets()`.

### Cross-Process Synchronization Flow

```mermaid
sequenceDiagram
    participant User
    participant App as FichaApp (Host Process)
    participant Group as App Group UserDefaults
    participant WK as WidgetCenter / WidgetKit
    participant Ext as FichaWidgetExtension

    User->>App: Edit & Save WidgetDocument
    App->>App: FichaValidator.validate(document)
    App->>Group: FichaStore.upsert -> ficha.widget.documents.v1
    App->>WK: WidgetCenter.shared.reloadAllTimelines()
    WK->>Ext: timeline(for:in:)
    Ext->>Group: FichaStore(seedPresets: false).documents
    Ext->>Group: FichaStateStore.shared.allValues()
    Ext->>Ext: FichaDataFetcher.fetchWidgetPayload()
    Ext->>Ext: FichaTimelinePlanner.planTimeline()
    Ext-->>WK: Timeline(entries, policy: .after(nextRefresh))

    User->>Ext: Tap interactive button or toggle
    Ext->>Group: FichaActionIntent / FichaToggleIntent -> ficha.state.<key>
    Ext->>WK: WidgetCenter.shared.reloadAllTimelines()
    WK->>Ext: Re-render timeline with updated {{state.*}}
```

---

## 3. WidgetKit Timeline Planner & Data Pipeline

To keep the WidgetKit extension thin and thoroughly unit-testable under `swift test`, all widget selection, resolution, relevance calculation, family mapping, and timeline scheduling logic lives in `FichaTimelinePlanner` inside `FichaCore`.

### Widget Configuration & Entity Search (`SelectFichaWidgetIntent`)

`FichaWidget` registers an `AppIntentConfiguration` (`kind = "FichaWidget"`) backed by `SelectFichaWidgetIntent` and `FichaWidgetQuery: EntityStringQuery`:

1. **Available pool (`availableDocuments`)**: Returns saved documents from `FichaStore(seedPresets: false)`, falling back to `FichaPresets.all` when the store is empty (e.g., if a user adds a widget before opening `FichaApp` for the first time).
2. **Identifier lookup (`documents(for:)`)**: Checks `savedDocuments` first, then `fallbackCatalog`, preserving requested ID order and deduplicating repeated UUIDs.
3. **Search (`searchableDocuments(matching:)`)**: Matches case-insensitively across `document.name`, every supported `WidgetFamilyKind.displayName`, and the catalog entry's `searchableText` (subtitle, category title, and tags).
4. **Picker subtitle (`entitySubtitle(for:)`)**: Displays the primary family and extra override count (e.g., `"Medium · +2 sizes"`).

### Document Resolution Precedence

When WidgetKit requests a snapshot or timeline for a widget instance, `FichaTimelinePlanner.resolveDocument(selectedID:family:savedDocuments:fallbackCatalog:)` resolves the document in strict priority order:

1. Exact `selectedID` match in `savedDocuments`.
2. Exact `selectedID` match in `fallbackCatalog` (supports fresh installs prior to first launch).
3. First document in `savedDocuments` supporting the active `WidgetFamilyKind` (primary `family` or `familyLayouts` key).
4. First preset in `fallbackCatalog` supporting the active `WidgetFamilyKind`.
5. First saved document, else first catalog preset, else `FichaPresets.minimalClock`.

### Provider Lifecycle (`FichaTimelineProvider`)

| Method | Network Allowed? | Data Source | Purpose |
| :--- | :--- | :--- | :--- |
| `placeholder(in:)` | No | `FichaTimelinePlanner.sampleData(for:)` | Synchronous offline skeleton for redacted/placeholder rendering. |
| `snapshot(for:in:)` | `!context.isPreview` | `FichaDataFetcher.fetchWidgetPayload` | Instant offline-safe previews in the iOS/macOS Widget Gallery; live fetch when not a gallery preview. |
| `timeline(for:in:)` | Yes | `FichaDataFetcher.fetchWidgetPayload` + `FichaTimelinePlanner.planTimeline` | Full multi-entry timeline with prefetched images, Smart Stack relevance, and budgeted reload policy. |

`FichaWidgetEntryView` renders `FichaDocumentView(..., showsBackground: false)` and mounts `FichaDocumentBackgroundView` inside `.containerBackground(for: .widget)` while `FichaWidget` applies `.contentMarginsDisabled()`. This ensures edge-to-edge custom backgrounds and native StandBy / Lock Screen / iOS 26 desktop container behavior.

### Timeline Planning & Budget Protection (`FichaTimelinePlanner.planTimeline`)

```mermaid
flowchart LR
    Doc["WidgetDocument + Payload"] --> Entries["FichaTemplateEngine\nresolveTimelineEntries\n(up to 48 entries)"]
    Doc --> Rel["resolveRelevance\n(score >= 0, duration 0..7d)"]
    Entries --> Sort["Stable sort by date\n+ backfill now if all future"]
    Sort --> Anchor["Clamp refresh anchor\nmin(max(now, lastDate), now + 24h)"]
    Anchor --> Reload["nextRefresh = anchor +\nmax(5, refreshMinutes) min"]
    Rel --> Plan["FichaTimelinePlan\n(entries, nextRefresh, relevance)"]
    Reload --> Plan
```

Key invariants enforced by `FichaTimelinePlanner`:

- **Multi-entry expansion (`entriesPath`)**: When `document.entriesPath` points to an array of JSON objects in the payload, up to `FichaTemplateEngine.maxTimelineEntries` (`48`) entries are emitted. Each object's fields merge on top of the root payload. If an item provides a `date` field (ISO-8601, `yyyy-MM-dd`, or epoch seconds/milliseconds), that timestamp schedules the entry; otherwise entries step forward by `max(5, refreshMinutes)` minutes.
- **Immediate validity**: Entries are stably sorted by date (preserving original array order on ties). If the earliest entry lies in the future, a copy of its payload is prepended at `now` so WidgetKit never renders an empty widget while waiting.
- **Minimum refresh cadence**: `minimumRefreshMinutes = 5` prevents tight reload loops from exhausting WidgetKit's daily budget.
- **Refresh anchor horizon**: `maximumRefreshAnchorHorizonSeconds = 24 * 60 * 60` ensures that even if a remote feed contains far-future dates, the next timeline reload is anchored no more than 24 hours past `now`.
- **Smart Stack relevance**: `resolveRelevance(for:)` drops negative or non-finite scores and clamps `durationMinutes` (default `60`) to `0...10080` (`FichaRelevanceSpec.maxDurationMinutes`, 7 days) before constructing `TimelineEntryRelevance`.
- **Platform family matrix**: `supportedWidgetKitFamilies` exposes all 7 families on iOS (`.systemSmall`, `.systemMedium`, `.systemLarge`, `.systemExtraLarge`, `.accessoryCircular`, `.accessoryRectangular`, `.accessoryInline`) and the 4 Home/Desktop families on macOS.

### Data Fetching, Image Prefetching & Network Hardening

WidgetKit extensions cannot run SwiftUI `AsyncImage` during timeline rendering. `FichaDataFetcher` handles both JSON fetching and image prefetching in a single coordinated pipeline:

1. **Concurrent static prefetch**: `classifyImageURLs(for:)` walks `document.root` and all `familyLayouts` to separate literal `imageURL`s from templated `{{...}}` URLs. Static image URLs prefetch concurrently via `async let` alongside `fetchData(for:)`.
2. **Dynamic image pass**: Once JSON arrives (or falls back to `sampleJSON`), templated `imageURL` values are evaluated via `FichaTemplateEngine` and prefetched within the remaining budget (`FichaDataFetcher.maxPrefetchedImages = 12`).
3. **Interactive state overlay**: `FichaStateStore.shared.allValues()` is merged into `payload["state"]` so templates (`{{state.*}}`) always reflect the latest `AppIntent` interactions.
4. **Hardened transport (`FichaNetwork` & `FichaURLPolicy`)**:
   - Ephemeral `URLSessionConfiguration` (`httpCookieStorage = nil`, `httpShouldSetCookies = false`, `waitsForConnectivity = false`), `requestTimeout = 8s`, `resourceTimeout = 15s`.
   - Streaming chunk reader cancels immediately on non-2xx status, oversized `Content-Length`, or exceeding byte limits (`maxJSONBytes = 1,000,000`, `maxImageBytes = 1,500,000`, `maxResponseBytesForWebhook = 64,000`, `maxWebhookBodyBytes = 8,192`).
   - Redirect delegate validates every redirect target against `FichaURLPolicy.isAllowedRemoteURL(_:)`.
   - **SSRF & LAN protection**: Remote fetches (data sources, images, webhooks) require `https://`, reject embedded credentials (`user`/`password`), and block `localhost`, `*.localhost`, `*.local`, `*.internal`, private/loopback/link-local/CGNAT/multicast IPv4 (`0/8`, `10/8`, `127/8`, `169.254/16`, `172.16/12`, `192.168/16`, `100.64/10`, `>=224`), and private/link-local/ULA/IPv4-mapped IPv6 (`::`, `::1`, `fe80::/10`, `fc00::/7`, `::ffff:*`).
   - **Header filtering**: Data source requests forward at most `maxHeaders = 10` headers and strip `host`, `content-length`, `connection`, and `transfer-encoding`.
   - **Deep-link filtering**: `widgetURL` and node `url` links permit custom app schemes (`shortcuts://`, `calshow://`, `myapp://`, etc.) while blocking `javascript`, `data`, `file`, `blob`, `vbscript`, and `about`.

---

## 4. Shared Renderer & Visual Studio Architecture

### Rendering Pipeline

`FichaDocumentView` executes a deterministic two-step pipeline shared across `GalleryView`, `WidgetEditorView`, `FichaHeroCollageView`, and `FichaWidgetExtension`:

1. **Theme resolution**: `WidgetThemeResolver.resolve(document)` folds any attached `WidgetTheme` into document defaults (`background`, `accentHex`) and unset node properties across `root` and `familyLayouts` in a single pass. Explicit node properties and modifiers always take precedence.
2. **Recursive view synthesis**: `FichaNodeRenderer` walks the active `WidgetNode` tree (`resolvedRoot(for: family)`), tracking each node's child-index path (`[Int]`, root = `[]`), applying `FichaNodeModifierApplier`, wrapping allowed `node.url` links in SwiftUI `Link`, and attaching `FichaNodeSelectionOverlay` when `selectedPath == path` in the visual builder.

### Two-Way Visual + JSON Builder (`WidgetBuilderState`)

`WidgetBuilderState` (`@MainActor @Observable`) encapsulates all editing state independently of SwiftUI views:

- **Per-family editing**: `activeRoot` resolves to `familyLayouts[activeFamily]` when an override exists, or falls back to `document.root`. Mutations (`insert`, `addComponent`, `moveUp`/`moveDown`/`move`, `duplicate`, `wrap`, `delete`, `setNode`, `updateNode`) target `activeRoot` and automatically remap `selectedPath` across moves, wraps, and deletes.
- **Lossless 2-way JSON sync**: While typing in JSON mode (`setJSONText`), `jsonText` is preserved verbatim (cursor-safe, no unexpected reformatting). Valid JSON immediately updates `document`; invalid JSON retains the last valid document for live preview while publishing `jsonErrors` from `FichaValidator`. Visual edits regenerate canonical pretty-printed sorted-key JSON only when the raw text no longer matches `document` (tolerating ISO-8601 whole-second truncation on `updatedAt`).
- **Undo / Redo**: Captures up to `100` `Snapshot` frames (`document`, `jsonText`, `selectedPath`), preserving preview family alignment when undoing JSON edits that change primary `family`.

### Deterministic Screenshot Harness

`ScreenshotMode.swift` (`FichaScreenshotConfig`) and `WidgetCollageView.swift` (`FichaHeroCollageView`) support reproducible documentation and App Store captures when launched with `--ficha-screenshot-mode`:

- Pins clocks and countdowns to `2026-12-28 09:41` (`fixedReferenceDate`).
- Merges realistic non-persisted `seededPreviewState` (`water_cups`, `steps`, `todo_1..6`, `mood`, `sessions`, etc.) into previews without writing to `FichaStateStore`.
- Supports CLI flags `--ficha-tab` (`gallery|widgets|builder`), `--ficha-preset`, `--ficha-select-node` (`root` or dot-separated path like `0.2`), and `--ficha-appearance` (`light|dark`).

---

## 5. Liquid Glass Architecture

Ficha implements native Apple Liquid Glass across both **widget content** (`FichaCore`) and **application chrome** (`FichaApp`), with graceful material fallbacks on OS versions prior to iOS 26 / macOS 26.

```mermaid
flowchart TB
    subgraph WidgetLayer["Widget Content (FichaCore)"]
        BG["WidgetBackground.liquidGlass\n(FichaDocumentBackgroundView)"]
        Surf["WidgetNodeSurface.liquidGlass\n(FichaNodeSurfaceModifier)"]
        Acc["Accented / Tinted Mode\n(@Environment widgetRenderingMode)"]
    end

    subgraph AppLayer["Host App Chrome (Apps/FichaApp)"]
        Container["GlassEffectContainer\n(GalleryView & BuilderPreviewCanvas)"]
        Cap["LiquidGlassCapsuleModifier\n(Floating Toasts)"]
        Chip["LiquidGlassChipModifier\n(Category & Liquid Glass Chips)"]
        Backdrop["LiquidGlassBackdropChipModifier\n(Wallpaper / Dark / Light Chips)"]
    end

    subgraph Runtime["OS Availability Dispatch"]
        OS26["iOS 26.0+ / macOS 26.0+\n.glassEffect(.regular / .tint, in: shape)"]
        Legacy["iOS 17–25 / macOS 14–25\n.ultraThinMaterial / tinted Capsule"]
    end

    BG --> OS26
    BG --> Legacy
    Surf --> OS26
    Surf --> Legacy
    Container --> Chip
    Container --> Backdrop
    Cap --> OS26
    Cap --> Legacy
    Chip --> OS26
    Chip --> Legacy
    Backdrop --> OS26
    Backdrop --> Legacy
```

### Widget-Level Liquid Glass (`FichaCore`)

1. **Document background (`WidgetBackground.Kind.liquidGlass`)**:
   - In `FichaDocumentBackgroundView`, non-accessory families apply:
     - **iOS 26.0+ / macOS 26.0+**: `Color.clear.glassEffect(.regular, in: RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous))`
     - **Earlier OS versions**: `Rectangle().fill(.ultraThinMaterial)`
   - Lock Screen accessory families (`accessoryCircular`, `accessoryRectangular`, `accessoryInline`) always render `Color.clear` so WidgetKit's native vibrant glass/backdrop remains unobstructed.
2. **Container/node glass surfaces (`WidgetNodeSurface.liquidGlass`)**:
   - Setting `modifiers.surface = .liquidGlass` invokes `FichaNodeSurfaceModifier`, applying `.glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))` on iOS/macOS 26+ and `.background(.ultraThinMaterial, in: shape)` on earlier releases.
   - When `modifiers.surface != nil`, `FichaNodeModifierApplier.resolvedBackground` intentionally skips any solid `modifiers.background` hex fill so opaque fills do not occlude the glass refraction.
   - `FichaLayoutAuditor` enforces `liquidGlassUnpaddedSurface`, warning whenever a `liquidGlass` surface node omits `padding > 0` or `cornerRadius > 0`.
3. **WidgetKit Accented / Tinted & StandBy Adaptation**:
   - `FichaNodeModifierApplier` reads `@Environment(\.widgetRenderingMode)`. When `widgetRenderingMode != .fullColor` (tinted Home Screen, StandBy night mode, or Lock Screen), solid node `modifiers.background` fills automatically soften to `color.opacity(0.18)` so cards retain legibility without washing out.
   - Hero data primitives (`gauge`, `sparkline`, `chart`, `symbol`, `badge`, `liveDate`, plus `text` nodes with explicit point size `>= 24`) automatically apply `.widgetAccentable()` via `isHeroAccentableNode(_:)` unless explicitly overridden with `modifiers.accentable`.
4. **Built-in Liquid Glass Themes & Showcase Catalog**:
   - Nine of the 24 built-in themes use `.liquidGlass` backgrounds (`Liquid Glass`, `Aurora Glass`, `Amber Glass`, `Rose Quartz Glass`, `Obsidian Mono Glass`, `Emerald Glass`, `Cobalt Glass`, `Violet Prism Glass`, `Frosted Alabaster Glass`).
   - The `FichaPresets+LiquidGlass*.swift` files provide 50 Liquid Glass widgets, spanning telemetry, health readiness, Widgetsmith-style clocks/calendars, StandBy nightstand, boarding passes, hydration/medication, portfolio pulse, AQI/UV, DevOps deploys, smart home, and horizon rings, directly filterable via the **Liquid Glass** chip in `GalleryView`.

### App Chrome Liquid Glass (`Apps/FichaApp/LiquidGlassChrome.swift`)

- **`GlassEffectContainer`**: Wraps adjacent filter chips in `GalleryView` (`spacing: 8`) and backdrop chips in `BuilderPreviewCanvas` (`spacing: 6`) on iOS/macOS 26+ so neighboring glass elements share an optical merge context.
- **`LiquidGlassCapsuleModifier`**: Styles floating gallery confirmation toasts (`Added "..."`).
- **`LiquidGlassChipModifier(isSelected:)`**: Renders gallery category and Liquid Glass filter chips with `.glassEffect(.regular.tint(Color.accentColor), in: Capsule())` when active, falling back to a tinted `Capsule` on earlier OS versions.
- **`LiquidGlassBackdropChipModifier(isSelected:)`**: Renders builder preview backdrop toggles (`Wallpaper`, `Dark`, `Light`) with `.glassEffect(.regular.tint(Color.accentColor.opacity(0.45)), in: Capsule())` plus a subtle accent border.

---

## 6. iPhone Duo & Large-Display Adaptation

Ficha is built exclusively with system SwiftUI navigation and toolbar containers (`TabView`, `NavigationSplitView`, `NavigationStack`, `.toolbar`, `Menu`, `.sheet`, `Form`/`List`) so it adapts seamlessly across compact iPhones, iPad Split View/Slide Over, macOS desktop windows, and foldable iPhone Duo displays.

### Compiler & SDK Gating Strategy

All iOS 27.0 and 27.1 Duo-specific APIs are double-gated with compile-time and runtime checks:

```swift
#if os(iOS) && compiler(>=6.4)
if #available(iOS 27.0, *) {
    // iOS 27+ Duo APIs
}
#endif
```

- Keeps macOS 14–26 and earlier iOS toolchains compiling cleanly with zero conditional drift.
- `ci_scripts/ci_pre_xcodebuild.sh` verifies `iPhoneOS SDK >= 27` during Xcode Cloud iOS archive builds so Duo optimizations cannot be silently compiled out of App Store or TestFlight builds.

### Duo & Large-Display Adaptation Matrix

| Surface | File | iOS 27+ / Duo Behavior | Earlier iOS / macOS Fallback |
| :--- | :--- | :--- | :--- |
| **Root Tab Navigation** | `Apps/FichaApp/FichaApp.swift` | `.tabViewStyle(.sidebarAdaptable)` + `.defaultTabBarPlacement(.sidebar)` via `sidebarAdaptableTabViewStyle()` | `.tabViewStyle(.sidebarAdaptable)` on iOS 18+/macOS 15+; standard `TabView` on iOS 17/macOS 14 |
| **My Widgets Split View** | `Apps/FichaApp/MyWidgetsView.swift` | `NavigationSplitView` (`.balanced`) with `.navigationSplitViewColumnWidth(min: 240, ideal: 300)` — **omits `max:` on iOS** so fold-aligned poses can widen the sidebar directly to the hinge | Same on iOS; capped at `max: 420` on macOS |
| **Editor Toolbar Compression** | `Apps/FichaApp/WidgetEditorView.swift`, `FichaApp.swift` | `.duoPrefersToolbarItemsCompression()` -> `.toolbarVerticalCompressionBehavior(.prefersToolbarItems)` (iOS 27.1+) | Standard horizontal toolbar |
| **Editor Pinned & Overflow Actions** | `Apps/FichaApp/WidgetEditorView.swift` | Save in `.topBarPinnedTrailing`, Undo/Redo in `.bottomBar`, Export JSON in `.topBarTrailing`, secondary actions (`Add Component`, `Document Inspector`, `Visual Mode`, `JSON Mode`, `JSON Schema`) inside `ToolbarOverflowMenu` (iOS 27.0+) | `editorFallbackToolbar` using `.primaryAction` and `.secondaryAction` |
| **Sidebar Add Action** | `Apps/FichaApp/MyWidgetsView.swift` | `Add Widget` menu pinned to `.topBarPinnedTrailing` (iOS 27.0+) | `.primaryAction` |
| **Modal Sheet Toolbars** | `DocumentInspectorView`, `NodeInspectorView`, `ComponentPaletteSheet`, `SchemaHelpSheet`, `SFSymbolPicker` | `.duoDisableVerticalToolbar()` -> `.toolbarVerticalBehavior(.disabled)` (iOS 27.1+) keeps compact sheet chrome horizontal; paired with `.formPresentationSizing()` (`.presentationSizing(.form)` on iOS 18+/macOS 15+) | Standard modal sheet presentation |
| **Every Toolbar Button** | All `Apps/FichaApp/` views | Uses `Button("Title", systemImage: ...)` so vertical bars can display crisp SF Symbols while retaining full VoiceOver labels and keyboard shortcuts | Identical accessible button definitions |

### Narrow-Pane, Fold & Dynamic Type Layout Resilience

- **True-size scaled previews (`WidgetPreviewFrame`)**: Lays out `FichaDocumentView` at the exact WidgetKit point dimensions (`family.previewSize`) and selects the widest fitting scale tier (`1.0×`, `0.8×`, `0.6×`, `0.45×` of `maxWidth`) via `ViewThatFits(in: .horizontal)` + `.scaleEffect(scale)` (scaling down only, never up). This preserves WidgetKit proportions on narrow half-screen Duo panes and Slide Over windows.
- **Responsive control bars**: `BuilderPreviewCanvas` and `BuilderJSONEditor` wrap horizontal control clusters in `ViewThatFits(in: .horizontal)` so controls automatically stack vertically when width tightens.
- **Readable maximum widths**:
  - `GalleryView`: `LazyVGrid(.adaptive(minimum: 300), spacing: 20)` constrained to `maxWidth: 1400`.
  - `WidgetEditorView`: centered studio column constrained to `maxWidth: 900`.
  - `SettingsView`: grouped form constrained to `maxWidth: 720`.
- **Accessibility & Dynamic Type**: Views read `@Environment(\.dynamicTypeSize)` to lift single-line truncation at accessibility text sizes, `@ScaledMetric` scales sidebar accent bars proportionally, and `GalleryView` respects `@Environment(\.accessibilityReduceMotion)` while announcing newly added presets via `AccessibilityNotification.Announcement`.
