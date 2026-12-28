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

    var body: some View {
        ViewThatFits(in: .horizontal) {
            preview(fittingWidth: maxWidth)
            preview(fittingWidth: maxWidth * 0.8)
            preview(fittingWidth: maxWidth * 0.6)
            preview(fittingWidth: maxWidth * 0.45)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Preview of \(document.name), \(family.displayName) widget"))
    }

    private func preview(fittingWidth width: CGFloat) -> some View {
        let base = family.previewSize
        let scale = min(1, width / base.width)
        let effectiveData = FichaScreenshotConfig.current.isEnabled
            ? FichaScreenshotConfig.mergingSeededState(into: data)
            : data
        return FichaDocumentView(document: document, family: family, data: effectiveData, images: images, now: now)
            .modifier(OptionalPreviewColorScheme(colorScheme: colorScheme))
            .frame(width: base.width, height: base.height)
            .background(family.isAccessory ? Color.black.opacity(0.85) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
            .scaleEffect(scale)
            .frame(width: base.width * scale, height: base.height * scale)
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
