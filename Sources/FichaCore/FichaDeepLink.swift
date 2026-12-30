import Foundation

/// Resolves URLs that WidgetKit delivers to the containing app.
///
/// Every `widgetURL` and `Link` tap in a widget opens Ficha first, whatever the URL's scheme, so the app has to
/// decide what happens next: show one of its own screens, or forward the URL to the app that owns it.
public enum FichaDeepLink {
    /// In-app scheme. These URLs are never forwarded to the system, which could hand them straight back.
    public static let scheme = "ficha"

    /// Top-level app destinations reachable from a deep link.
    public enum Tab: Sendable, Hashable {
        case gallery
        case myWidgets
        case customizer
        case settings
    }

    public enum Route: Sendable, Hashable {
        /// Open the saved widget with this `id` in the editor.
        case editWidget(UUID)
        case tab(Tab)
        /// Hand the URL to the system. Never carries a `ficha` URL.
        case external(URL)
        /// Unsafe or malformed URL: do nothing.
        case ignore
    }

    /// Platform whose system app URLs `ficha://open/<app>` resolves to. A parameter rather than a compile-time
    /// table so both variants are testable from a macOS test run.
    enum Platform: CaseIterable {
        case iOS
        case macOS

        static var current: Platform {
            #if os(macOS)
            return .macOS
            #else
            return .iOS
            #endif
        }
    }

    /// Resolves a URL delivered to the app's `onOpenURL`.
    public static func route(_ url: URL) -> Route {
        route(url, platform: .current)
    }

    static func route(_ url: URL, platform: Platform) -> Route {
        guard url.scheme?.lowercased() == scheme else {
            return FichaURLPolicy.isAllowedLinkURL(url) ? .external(url) : .ignore
        }

        // `ficha://open/notes` parses as host `open` + path `/notes`.
        let segments = ([url.host ?? ""] + url.pathComponents)
            .filter { !$0.isEmpty && $0 != "/" }
            .map { $0.lowercased() }

        guard let first = segments.first else { return .tab(.myWidgets) }
        switch first {
        case "widget":
            guard segments.count == 2, let id = UUID(uuidString: segments[1]) else { return .tab(.myWidgets) }
            return .editWidget(id)
        case "open":
            guard segments.count == 2 else { return .tab(.myWidgets) }
            if let destination = tab(named: segments[1]) { return .tab(destination) }
            if let appURL = systemAppURL(named: segments[1], platform: platform) { return .external(appURL) }
            return .tab(.myWidgets)
        default:
            return .tab(tab(named: first) ?? .myWidgets)
        }
    }

    /// Schemes that only show something, or ask the user again before acting.
    private static let trustedSchemes: Set<String> = [
        "http", "https", "mailto", "tel", "sms", "facetime", "maps", "music", "weather", "photos-redirect", "shoebox",
        "calshow", "ical", "message", "mobilenotes", "notes", "x-apple-reminderkit", "x-apple.reminders",
        "x-apple.systempreferences"
    ]

    /// Whether the app should ask before forwarding `url` from a widget tap.
    ///
    /// Widget specs can be imported from anywhere, and some schemes act on arrival (`shortcuts://run-shortcut`)
    /// or connect to a server (`smb`, `ssh`). A bare `scheme://` only launches an app, so it needs no prompt.
    public static func requiresConfirmation(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return true }
        if trustedSchemes.contains(scheme) { return false }
        return url.absoluteString.lowercased() != "\(scheme)://"
    }

    /// Deep link that opens the widget with `id` in the editor.
    public static func editURL(for id: UUID) -> URL {
        // A UUID string only contains hex digits and hyphens, so this always parses.
        URL(string: "\(scheme)://widget/\(id.uuidString)")!
    }

    /// Whole-widget tap URL for a document that has no usable `widgetURL` of its own.
    ///
    /// Returns `nil` when `FichaDocumentView` already applies the document's own URL, because WidgetKit's behavior
    /// is undefined with more than one `widgetURL` in a hierarchy. Keep this check in step with that view.
    public static func defaultTapURL(for document: WidgetDocument) -> URL? {
        if let rawURL = document.widgetURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawURL.isEmpty,
           let url = URL(string: rawURL),
           FichaURLPolicy.isAllowedLinkURL(url) {
            return nil
        }
        return editURL(for: document.id)
    }

    private static func tab(named name: String) -> Tab? {
        switch name {
        case "gallery": .gallery
        case "widgets": .myWidgets
        case "studio", "customizer": .customizer
        case "settings": .settings
        default: nil
        }
    }

    /// System URL for an Apple app, or `nil` when the platform offers no public way to open it
    /// (Terminal and Focus settings on iOS, Terminal on macOS).
    private static func systemAppURL(named name: String, platform: Platform) -> URL? {
        let raw: String? = switch (name, platform) {
        case ("notes", .iOS): "mobilenotes://"
        case ("notes", .macOS): "notes://"
        case ("calendar", .iOS): "calshow://"
        case ("calendar", .macOS): "ical://"
        case ("mail", _): "message://"
        case ("reminders", _): "x-apple-reminderkit://"
        case ("focus", .macOS): "x-apple.systempreferences:com.apple.Focus-Settings.extension"
        default: nil
        }
        return raw.flatMap { URL(string: $0) }
    }
}
