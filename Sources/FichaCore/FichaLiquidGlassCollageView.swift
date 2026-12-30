import SwiftUI

/// Canvas backdrop styles supported by `FichaLiquidGlassCollageView`.
public enum FichaCollageBackdrop: String, CaseIterable, Sendable, Hashable {
    /// Rich luminous wallpaper gradient highlighting Liquid Glass translucency.
    case wallpaper
    /// Deep OLED-inspired StandBy night backdrop for bedside & Lock Screen showcase renders.
    case standBy
}

/// Curated 13-widget Liquid Glass & StandBy showcase spanning clocks, health readiness,
/// weather curves, system telemetry, markets, travel boarding passes, progress rings,
/// interactive habits, launchers, editorial typography, and Lock Screen accessories.
public enum FichaLiquidGlassCollageCatalog {
    public static let rowOne: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "glass-clock-agenda", document: FichaPresets.glassWidgetsmithClockCalendar, family: .medium),
        FichaHeroCollageItem(id: "glass-health-readiness", document: FichaPresets.glassRoHealthReadiness, family: .medium),
        FichaHeroCollageItem(id: "glass-weather-briefing", document: FichaPresets.glassWeatherBriefing, family: .medium)
    ]

    public static let rowTwo: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "glass-system-pulse", document: FichaPresets.glassSystemPulse, family: .medium),
        FichaHeroCollageItem(id: "glass-market-pulse", document: FichaPresets.glassMarketPortfolioPulse, family: .medium),
        FichaHeroCollageItem(id: "glass-flight-boarding", document: FichaPresets.glassFlightBoardingPass, family: .medium)
    ]

    public static let smallRow: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "glass-year-rings", document: FichaPresets.glassYearHorizonRings, family: .small),
        FichaHeroCollageItem(id: "glass-hydration-meds", document: FichaPresets.glassHydrationMedication, family: .small),
        FichaHeroCollageItem(id: "glass-command-dock", document: FichaPresets.glassCommandLauncher, family: .small),
        FichaHeroCollageItem(id: "glass-editorial-quote", document: FichaPresets.glassEditorialQuotePhoto, family: .small)
    ]

    public static let lockScreenItems: [FichaHeroCollageItem] = [
        FichaHeroCollageItem(id: "glass-lock-circular", document: FichaPresets.glassStandByNightstand, family: .accessoryCircular),
        FichaHeroCollageItem(id: "glass-lock-rectangular", document: FichaPresets.glassWidgetsmithClockCalendar, family: .accessoryRectangular),
        FichaHeroCollageItem(id: "glass-lock-inline", document: FichaPresets.glassStandByNightstand, family: .accessoryInline)
    ]

    public static var allItems: [FichaHeroCollageItem] {
        rowOne + rowTwo + smallRow + lockScreenItems
    }

    /// Runs `FichaLayoutAuditor` against every unique document in the Liquid Glass showcase.
    public static func auditShowcase() -> FichaLayoutAuditReport {
        var seen = Set<UUID>()
        var uniqueDocs: [WidgetDocument] = []
        for item in allItems where seen.insert(item.document.id).inserted {
            uniqueDocs.append(item.document)
        }
        return FichaLayoutAuditor().auditReport(uniqueDocs)
    }
}

/// Pure SwiftUI Liquid Glass & StandBy showcase collage rendered directly from `FichaDocumentView`
/// via `ImageRenderer`, guaranteed pixel-identical to WidgetKit on iOS, iPadOS, and macOS.
public struct FichaLiquidGlassCollageView: View {
    public let colorScheme: ColorScheme
    public let backdrop: FichaCollageBackdrop
    public let now: Date

    public init(
        colorScheme: ColorScheme = .dark,
        backdrop: FichaCollageBackdrop = .wallpaper,
        now: Date = FichaScreenshotConfig.fixedReferenceDate
    ) {
        self.colorScheme = colorScheme
        self.backdrop = backdrop
        self.now = now
    }

    private var effectiveColorScheme: ColorScheme {
        backdrop == .standBy ? .dark : colorScheme
    }

    public var body: some View {
        VStack(spacing: 24) {
            header

            HStack(spacing: 20) {
                ForEach(FichaLiquidGlassCollageCatalog.rowOne) { item in
                    widgetTile(item)
                }
            }

            HStack(spacing: 20) {
                ForEach(FichaLiquidGlassCollageCatalog.rowTwo) { item in
                    widgetTile(item)
                }
            }

            HStack(spacing: 20) {
                ForEach(FichaLiquidGlassCollageCatalog.smallRow) { item in
                    widgetTile(item)
                }
                standByAccessoryCard
            }
        }
        .padding(32)
        .background(canvasBackground)
        .environment(\.colorScheme, effectiveColorScheme)
    }

    private var header: some View {
        let glassCount = FichaPresets.all.filter { $0.resolvedBackground.type == .liquidGlass }.count
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ficha Liquid Glass Studio")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(effectiveColorScheme == .dark ? Color.white : Color(red: 0.08, green: 0.11, blue: 0.18))
                Text("\(glassCount) Liquid Glass widgets · \(FichaPresets.all.count) total presets · WidgetKit multi-family & StandBy ready")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(effectiveColorScheme == .dark ? Color.white.opacity(0.76) : Color(red: 0.22, green: 0.28, blue: 0.38))
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: backdrop == .standBy ? "bed.double.fill" : (effectiveColorScheme == .dark ? "sparkles" : "sun.max.fill"))
                Text(backdrop == .standBy ? "StandBy OLED" : (effectiveColorScheme == .dark ? "Dark Glass" : "Light Glass"))
            }
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(effectiveColorScheme == .dark ? Color.white.opacity(0.92) : Color(red: 0.12, green: 0.16, blue: 0.26))
            .background(
                Capsule()
                    .fill(effectiveColorScheme == .dark ? Color.white.opacity(0.14) : Color.white.opacity(0.65))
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
                    effectiveColorScheme == .dark ? Color.white.opacity(0.20) : Color.white.opacity(0.55),
                    lineWidth: 1
                )
        )
        .shadow(
            color: Color.black.opacity(effectiveColorScheme == .dark ? 0.45 : 0.16),
            radius: 18,
            y: 8
        )
    }

    private var standByAccessoryCard: some View {
        let cardSize = WidgetFamilyKind.medium.previewSize
        let inlineItem = FichaLiquidGlassCollageCatalog.lockScreenItems[2]
        let circularItem = FichaLiquidGlassCollageCatalog.lockScreenItems[0]
        let rectItem = FichaLiquidGlassCollageCatalog.lockScreenItems[1]

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "bed.double.fill")
                    .font(.system(size: 11, weight: .semibold))
                Text("Liquid Glass Lock Screen & StandBy")
                    .font(.system(size: 12, weight: .semibold))
                Spacer()
                Text("09:41")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .foregroundStyle(Color.white.opacity(0.90))

            FichaDocumentView(
                document: inlineItem.document,
                family: inlineItem.family,
                data: FichaHeroCollageCatalog.sampleData(for: inlineItem.document),
                images: [:],
                now: now
            )
            .frame(height: 22)
            .padding(.horizontal, 10)
            .background(Color.white.opacity(0.14), in: Capsule())

            HStack(spacing: 14) {
                FichaDocumentView(
                    document: circularItem.document,
                    family: circularItem.family,
                    data: FichaHeroCollageCatalog.sampleData(for: circularItem.document),
                    images: [:],
                    now: now
                )
                .frame(width: 68, height: 68)
                .background(Color.white.opacity(0.14), in: Circle())

                FichaDocumentView(
                    document: rectItem.document,
                    family: rectItem.family,
                    data: FichaHeroCollageCatalog.sampleData(for: rectItem.document),
                    images: [:],
                    now: now
                )
                .frame(width: 172, height: 68)
                .background(
                    Color.white.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
            }
        }
        .padding(16)
        .frame(width: cardSize.width, height: cardSize.height)
        .background(
            LinearGradient(
                colors: backdrop == .standBy
                    ? [Color(red: 0.06, green: 0.02, blue: 0.03), Color(red: 0.14, green: 0.03, blue: 0.05)]
                    : [Color(red: 0.09, green: 0.18, blue: 0.36), Color(red: 0.24, green: 0.14, blue: 0.38)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: WidgetFamilyKind.medium.previewCornerRadius, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: WidgetFamilyKind.medium.previewCornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 18, y: 8)
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private var canvasBackground: some View {
        switch backdrop {
        case .standBy:
            LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.01, blue: 0.02),
                    Color(red: 0.08, green: 0.02, blue: 0.03),
                    Color(red: 0.02, green: 0.01, blue: 0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .wallpaper:
            if colorScheme == .dark {
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.16, blue: 0.36),
                        Color(red: 0.26, green: 0.14, blue: 0.42),
                        Color(red: 0.06, green: 0.28, blue: 0.34)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.78, green: 0.87, blue: 0.99),
                        Color(red: 0.88, green: 0.83, blue: 0.98),
                        Color(red: 0.79, green: 0.94, blue: 0.94)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }
}
