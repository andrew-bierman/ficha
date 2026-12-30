import SwiftUI

/// Descriptor for one card in the deterministic hero widget collage rendered for docs/README.
public struct FichaHeroCollageItem: Identifiable, Sendable {
    public let id: String
    public let document: WidgetDocument
    public let family: WidgetFamilyKind

    public init(id: String, document: WidgetDocument, family: WidgetFamilyKind) {
        self.id = id
        self.document = document
        self.family = family
    }
}

/// Curated 13-widget showcase spanning clocks, sparklines, interactive habit tallies, launchers,
/// finance, developer dashboards, editorial typography, and Lock Screen accessory families.
public enum FichaHeroCollageCatalog {
    public static let rowOne: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "split-flap", document: FichaPresets.retroSplitFlapClock, family: .medium),
        FichaHeroCollageItem(id: "sparkline-monitor", document: FichaPresets.sparklineMonitor, family: .medium),
        FichaHeroCollageItem(id: "github-pulse", document: FichaPresets.githubRepoPulse, family: .medium)
    ]

    public static let rowTwo: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "api-metric", document: FichaPresets.apiMetricCard, family: .medium),
        FichaHeroCollageItem(id: "world-clock", document: FichaPresets.worldClockTrio, family: .medium),
        FichaHeroCollageItem(id: "watchlist", document: FichaPresets.fourAssetWatchlistGrid, family: .medium)
    ]

    public static let smallRow: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "serif-date", document: FichaPresets.editorialSerifDate, family: .small),
        FichaHeroCollageItem(id: "quote-card", document: FichaPresets.editorialQuoteCard, family: .small),
        FichaHeroCollageItem(id: "ticker", document: FichaPresets.marketTickerSparkline, family: .small),
        FichaHeroCollageItem(id: "sticky-note", document: FichaPresets.pinnedStickyNote, family: .small)
    ]

    public static let lockScreenItems: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "lock-circular", document: FichaPresets.lockScreenDailyGoal, family: .accessoryCircular),
        FichaHeroCollageItem(id: "lock-rectangular", document: FichaPresets.lockScreenFocus, family: .accessoryRectangular),
        FichaHeroCollageItem(id: "lock-inline", document: FichaPresets.lockScreenFocus, family: .accessoryInline)
    ]

    public static var allItems: [FichaHeroCollageItem] {
        rowOne + rowTwo + smallRow + lockScreenItems
    }

    /// Parses offline `sampleJSON` for a preset and merges deterministic seeded interactive state.
    public static func sampleData(for document: WidgetDocument) -> [String: Any] {
        var base: [String: Any] = [:]
        if let raw = document.dataSource?.sampleJSON,
           let jsonData = raw.data(using: .utf8),
           let dict = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
            base = dict
        }
        return FichaScreenshotConfig.mergingSeededState(into: base)
    }
}

/// Pure SwiftUI hero collage rendered directly from `FichaDocumentView` via `ImageRenderer`.
/// Guaranteed pixel-identical to what WidgetKit draws on iOS, iPadOS, and macOS.
public struct FichaHeroCollageView: View {
    public let colorScheme: ColorScheme
    public let now: Date

    public init(colorScheme: ColorScheme, now: Date = FichaScreenshotConfig.fixedReferenceDate) {
        self.colorScheme = colorScheme
        self.now = now
    }

    public var body: some View {
        VStack(spacing: 24) {
            header

            HStack(spacing: 20) {
                ForEach(FichaHeroCollageCatalog.rowOne) { item in
                    widgetTile(item)
                }
            }

            HStack(spacing: 20) {
                ForEach(FichaHeroCollageCatalog.rowTwo) { item in
                    widgetTile(item)
                }
            }

            HStack(spacing: 20) {
                ForEach(FichaHeroCollageCatalog.smallRow) { item in
                    widgetTile(item)
                }
                lockScreenCard
            }
        }
        .padding(32)
        .background(canvasBackground)
        .environment(\.colorScheme, colorScheme)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ficha Widget Studio")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(colorScheme == .dark ? Color.white : Color(red: 0.08, green: 0.10, blue: 0.15))
                Text("\(FichaPresets.all.count) native SwiftUI + WidgetKit presets · 7 families · 17 primitives · lossless 2-way JSON")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.68) : Color(red: 0.28, green: 0.33, blue: 0.42))
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: colorScheme == .dark ? "moon.stars.fill" : "sun.max.fill")
                Text(colorScheme == .dark ? "Dark Mode" : "Light Mode")
            }
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.9) : Color(red: 0.14, green: 0.18, blue: 0.28))
            .background(
                Capsule()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.06))
            )
        }
    }

    private func widgetTile(_ item: FichaHeroCollageItem) -> some View {
        let size = item.family.previewSize
        let data = FichaHeroCollageCatalog.sampleData(for: item.document)
        return FichaDocumentView(
            document: item.document,
            family: item.family,
            data: data,
            images: [:],
            now: now
        )
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: item.family.previewCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: item.family.previewCornerRadius, style: .continuous)
                .strokeBorder(
                    colorScheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.08),
                    lineWidth: 1
                )
        )
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.42 : 0.14),
            radius: 16,
            y: 8
        )
    }

    private var lockScreenCard: some View {
        let lockSize = WidgetFamilyKind.medium.previewSize
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 11, weight: .semibold))
                Text("Lock Screen & StandBy")
                    .font(.system(size: 12, weight: .semibold))
                Spacer()
                Text("09:41")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .foregroundStyle(Color.white.opacity(0.88))

            // Inline accessory preview
            let inlineItem = FichaHeroCollageCatalog.lockScreenItems[2]
            FichaDocumentView(
                document: inlineItem.document,
                family: inlineItem.family,
                data: FichaHeroCollageCatalog.sampleData(for: inlineItem.document),
                images: [:],
                now: now
            )
            .frame(height: 22)
            .padding(.horizontal, 10)
            .background(Color.white.opacity(0.12), in: Capsule())

            HStack(spacing: 14) {
                let circularItem = FichaHeroCollageCatalog.lockScreenItems[0]
                FichaDocumentView(
                    document: circularItem.document,
                    family: circularItem.family,
                    data: FichaHeroCollageCatalog.sampleData(for: circularItem.document),
                    images: [:],
                    now: now
                )
                .frame(width: 68, height: 68)
                .background(Color.white.opacity(0.12), in: Circle())

                let rectItem = FichaHeroCollageCatalog.lockScreenItems[1]
                FichaDocumentView(
                    document: rectItem.document,
                    family: rectItem.family,
                    data: FichaHeroCollageCatalog.sampleData(for: rectItem.document),
                    images: [:],
                    now: now
                )
                .frame(width: 172, height: 68)
                .background(
                    Color.white.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
            }
        }
        .padding(16)
        .frame(width: lockSize.width, height: lockSize.height)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.11, green: 0.16, blue: 0.32),
                    Color(red: 0.22, green: 0.14, blue: 0.34)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: WidgetFamilyKind.medium.previewCornerRadius, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: WidgetFamilyKind.medium.previewCornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.42 : 0.14),
            radius: 16,
            y: 8
        )
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private var canvasBackground: some View {
        if colorScheme == .dark {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.07, blue: 0.12),
                    Color(red: 0.08, green: 0.10, blue: 0.17),
                    Color(red: 0.06, green: 0.08, blue: 0.13)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.96, blue: 0.99),
                    Color(red: 0.90, green: 0.93, blue: 0.98),
                    Color(red: 0.95, green: 0.96, blue: 0.99)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}
