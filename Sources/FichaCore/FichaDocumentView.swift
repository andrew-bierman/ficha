import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

public extension EnvironmentValues {
    /// Set by the widget extension where WidgetKit cannot draw `glassEffect`: a widget that uses it comes out
    /// blank, content included. Glass is then drawn with plain fills.
    @Entry var fichaUsesFlatGlass: Bool = false
}

/// Renders a complete `WidgetDocument` including its background, accent, and recursive `root` node.
/// Shared by both `FichaApp` (live previews) and `FichaWidget` (WidgetKit extension) for 100% identical rendering.
public struct FichaDocumentView: View {
    public let document: WidgetDocument
    public let family: WidgetFamilyKind
    public let data: [String: Any]
    public let images: [String: Data]
    public let now: Date
    /// Child-index path of the node highlighted by the builder (root is `[]`); `nil` disables highlighting.
    public let selectedPath: [Int]?
    /// Whether to render the document background inside the view's `ZStack`.
    /// `FichaWidget` passes `false` and supplies `FichaDocumentBackgroundView` via `.containerBackground(for: .widget)`.
    public let showsBackground: Bool

    public init(
        document: WidgetDocument,
        family: WidgetFamilyKind? = nil,
        data: [String: Any] = [:],
        images: [String: Data] = [:],
        now: Date = Date(),
        selectedPath: [Int]? = nil,
        showsBackground: Bool = true
    ) {
        self.document = document
        self.family = family ?? document.family
        self.data = data
        self.images = images
        self.now = now
        self.selectedPath = selectedPath
        self.showsBackground = showsBackground
    }

    /// Resolves only the active `family`'s root node against `document.theme` instead of cloning
    /// every entry in `document.familyLayouts` on each render.
    public static func resolvedActiveRoot(for document: WidgetDocument, family: WidgetFamilyKind) -> WidgetNode {
        let activeRoot = document.resolvedRoot(for: family)
        guard let theme = document.theme else { return activeRoot }
        var root = WidgetThemeResolver.resolve(activeRoot, theme: theme, originalAccentHex: document.accentHex)
        // The theme's border belongs to the widget's edge (drawn with the background), not around the content.
        if activeRoot.modifiers?.border == nil {
            root.modifiers?.border = nil
        }
        return root
    }

    @Environment(\.colorScheme) private var colorScheme

    public var body: some View {
        let rootNode = Self.resolvedActiveRoot(for: document, family: family)
        let content = ZStack {
            if showsBackground {
                FichaDocumentBackgroundView(document: document, family: family)
            }
            FichaNodeRenderer(
                node: rootNode,
                accentHex: document.resolvedAccentHex,
                data: data,
                images: images,
                now: now,
                selectedPath: selectedPath
            )
        }
        .environment(\.colorScheme, family.isAccessory ? colorScheme : document.appearance ?? colorScheme)

        if let rawURL = document.widgetURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawURL.isEmpty,
           let url = URL(string: rawURL),
           FichaURLPolicy.isAllowedLinkURL(url) {
            content.widgetURL(url)
        } else {
            content
        }
    }
}

/// Renders a `WidgetDocument`'s background for both in-app previews and WidgetKit `.containerBackground(for: .widget)`.
public struct FichaDocumentBackgroundView: View {
    public let document: WidgetDocument
    public let family: WidgetFamilyKind
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.fichaUsesFlatGlass) private var usesFlatGlass

    public init(document: WidgetDocument, family: WidgetFamilyKind) {
        self.document = document
        self.family = family
    }

    public var body: some View {
        surface
            .environment(\.colorScheme, document.appearance ?? colorScheme)
            .overlay {
                if !family.isAccessory, let border = document.theme?.border, let color = Color(hex: border.hex) {
                    RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous)
                        .strokeBorder(color, lineWidth: min(max(border.width ?? 1, 0), 50))
                }
            }
    }

    @ViewBuilder
    private var surface: some View {
        let background = document.resolvedBackground
        if family.isAccessory {
            Color.clear
        } else {
            switch background.type {
            case .solid:
                Color(hex: background.hex ?? "#0F172A") ?? Color(red: 0.06, green: 0.09, blue: 0.16)
            case .gradient:
                let start = Color(hex: background.startHex ?? "#0F172A") ?? .black
                let end = Color(hex: background.endHex ?? "#1E293B") ?? .gray
                let direction = background.direction ?? .topLeadingToBottomTrailing
                LinearGradient(
                    colors: [start, end],
                    startPoint: direction.startPoint,
                    endPoint: direction.endPoint
                )
            case .system:
                Color.clear
            case .liquidGlass:
                if usesFlatGlass {
                    LinearGradient(
                        colors: (document.appearance == .light ? ["#F8FAFC", "#E2E8F0"] : ["#1E293B", "#0F172A"])
                            .compactMap { Color(hex: $0) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                } else if #available(iOS 26.0, macOS 26.0, *) {
                    Color.clear
                        .glassEffect(
                            // Dark glass is tinted so light text stays readable over a white backdrop.
                            document.appearance == .light ? .regular : .regular.tint(.black.opacity(0.4)),
                            in: RoundedRectangle(cornerRadius: family.previewCornerRadius, style: .continuous)
                        )
                } else {
                    Rectangle().fill(.ultraThinMaterial)
                }
            }
        }
    }
}

extension WidgetDocument {
    /// The appearance the widget's colors were chosen for, so text without an explicit color and glass surfaces
    /// do not flip with the system setting. `nil` follows the system (the `.system` background).
    var appearance: ColorScheme? {
        let background = resolvedBackground
        func luminance(_ hex: String?) -> Double? {
            hex.flatMap(FichaThemeContrastAuditor.relativeLuminance(of:))
        }
        switch background.type {
        case .solid:
            return (luminance(background.hex) ?? 0) > 0.4 ? .light : .dark
        case .gradient:
            let stops = [luminance(background.startHex) ?? 0, luminance(background.endHex) ?? 0]
            return (stops[0] + stops[1]) / 2 > 0.4 ? .light : .dark
        case .liquidGlass:
            // Glass is authored for light text; only a theme with dark text asks for light glass.
            return (luminance(theme?.foregroundHex) ?? 1) < 0.2 ? .light : .dark
        case .system:
            return nil
        }
    }
}
