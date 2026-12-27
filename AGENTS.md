# AGENTS.md

Contributor rules for `andrew-bierman/ficha` (native SwiftUI + WidgetKit app for iOS, iPadOS, and macOS).

## Build & Test

- Run SwiftPM unit tests with `nice -n 10 swift test`.
- Keep `project.yml` as the source of truth (`xcodegen generate`) and verify macOS + `iPhone Duo` Simulator builds (`Ficha.xcodeproj`, scheme `FichaApp`) on `macmini-andrew` when changing SwiftUI UI.

## Native SwiftUI & iPhone Duo

- Build screens with system containers (`NavigationStack`, `NavigationSplitView`, `.toolbar`, `Menu`, `.sheet`, `Form`/`List` with `Section`); never hide action bars with `.toolbar(.hidden, ...)` or add hand-built bottom/top/overlay action bars.
- Give every toolbar `Button` (including sheet actions) both a title and SF Symbol via `Button("Title", systemImage: ...)`, gate iOS 27.0/27.1+ vertical-bar APIs with `#if os(iOS) && compiler(>=6.4)` + `#available(iOS 27.0/27.1, *)`, and apply `.toolbarVerticalBehavior(.disabled)` / `.axisBehavior(.horizontalOnly)` where appropriate.

## Workflow

- Work on feature branches and merge via PR using Gitmoji commit subjects. See [REVIEW.md](REVIEW.md) for the review policy enforced on every PR.
