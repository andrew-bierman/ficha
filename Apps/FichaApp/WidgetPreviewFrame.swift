import SwiftUI
import FichaCore

/// Renders a widget at its true point size and scales it down (never up) to fit the available width.
/// Because the document is laid out at the real widget size and then scaled, the preview matches what
/// WidgetKit draws, and it still fits narrow iPhones, Split View / Slide Over panes, and Duo-style
/// half-screen windows.
struct WidgetPreviewFrame: View {
    let document: WidgetDocument
    let family: WidgetFamilyKind
    var data: [String: Any] = [:]
    var images: [String: Data] = [:]
    var maxWidth: CGFloat = 330
    /// Optional color scheme override for the pinned builder preview (nil follows the environment).
    var colorScheme: ColorScheme? = nil
    var now: Date = FichaScreenshotConfig.current.referenceDate

    private var distinctScales: [CGFloat] {
        let baseWidth = max(family.previewSize.width, 1)
        let candidateWidths: (CGFloat, CGFloat, CGFloat, CGFloat) = (
            maxWidth,
            maxWidth * 0.8,
            maxWidth * 0.6,
            maxWidth * 0.45
        )
        var scales: [CGFloat] = []
        scales.reserveCapacity(4)
        for width in [candidateWidths.0, candidateWidths.1, candidateWidths.2, candidateWidths.3] {
            let scale = min(1, width / baseWidth)
            if scales.last.map({ abs($0 - scale) > 0.001 }) ?? true {
                scales.append(scale)
            }
        }
        return scales
    }

    var body: some View {
        let base = family.previewSize
        let scales = distinctScales
        let effectiveData = FichaScreenshotConfig.current.isEnabled
            ? FichaScreenshotConfig.mergingSeededState(into: data)
            : data
        let baseCard = FichaDocumentView(
            document: document,
            family: family,
            data: effectiveData,
            images: images,
            now: now
        )
        // Lock screen previews sit on a near-black card, so they are always drawn as dark.
        .modifier(OptionalPreviewColorScheme(colorScheme: family.isAccessory ? .dark : colorScheme))
        .frame(width: base.width, height: base.height)
        .background(family.isAccessory ? Color.black.opacity(0.85) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)

        Group {
            if scales.count == 1 {
                scaledCard(baseCard, baseSize: base, scale: scales[0])
            } else {
                ViewThatFits(in: .horizontal) {
                    scaledCard(baseCard, baseSize: base, scale: scales[0])
                    if scales.count > 1 {
                        scaledCard(baseCard, baseSize: base, scale: scales[1])
                    }
                    if scales.count > 2 {
                        scaledCard(baseCard, baseSize: base, scale: scales[2])
                    }
                    if scales.count > 3 {
                        scaledCard(baseCard, baseSize: base, scale: scales[3])
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Preview of \(document.name), \(family.displayName) widget"))
    }

    private func scaledCard<Card: View>(_ card: Card, baseSize: CGSize, scale: CGFloat) -> some View {
        card
            .scaleEffect(scale)
            .frame(width: baseSize.width * scale, height: baseSize.height * scale)
    }
}

/// Applies an explicit color scheme only when the preview header requests Light or Dark mode.
private struct OptionalPreviewColorScheme: ViewModifier {
    let colorScheme: ColorScheme?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let colorScheme {
            content.environment(\.colorScheme, colorScheme)
        } else {
            content
        }
    }
}
