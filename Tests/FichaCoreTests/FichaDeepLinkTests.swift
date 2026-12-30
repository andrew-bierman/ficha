import XCTest
@testable import FichaCore

final class FichaDeepLinkTests: XCTestCase {
    private let widgetID = UUID(uuidString: "ABCDEF12-3456-7890-ABCD-EF1234567890")!

    private func route(
        _ raw: String,
        platform: FichaDeepLink.Platform = .current,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws -> FichaDeepLink.Route {
        FichaDeepLink.route(try XCTUnwrap(URL(string: raw), file: file, line: line), platform: platform)
    }

    private func makeDocument(widgetURL: String?) -> WidgetDocument {
        WidgetDocument(
            id: widgetID,
            name: "Deep Link",
            root: WidgetNode(type: .text, text: "Tap"),
            widgetURL: widgetURL
        )
    }

    // MARK: - ficha:// routes

    func testWidgetPathWithUUIDOpensEditor() throws {
        XCTAssertEqual(try route("ficha://widget/\(widgetID.uuidString)"), .editWidget(widgetID))
        XCTAssertEqual(try route("ficha://widget/\(widgetID.uuidString.lowercased())"), .editWidget(widgetID))
        XCTAssertEqual(try route("ficha://widget/\(widgetID.uuidString)/"), .editWidget(widgetID))
    }

    func testWidgetPathWithoutUUIDOpensMyWidgets() throws {
        for raw in ["ficha://widget/launch-timer", "ficha://widget", "ficha://widget/", "ficha://widget/\(widgetID)/extra"] {
            XCTAssertEqual(try route(raw), .tab(.myWidgets), raw)
        }
    }

    func testTabRoutes() throws {
        XCTAssertEqual(try route("ficha://gallery"), .tab(.gallery))
        XCTAssertEqual(try route("ficha://widgets"), .tab(.myWidgets))
        XCTAssertEqual(try route("ficha://settings"), .tab(.settings))
        XCTAssertEqual(try route("ficha://open/studio"), .tab(.customizer))
        XCTAssertEqual(try route("ficha://open/gallery"), .tab(.gallery))
    }

    func testSchemeAndPathAreCaseInsensitive() throws {
        XCTAssertEqual(try route("FICHA://Gallery"), .tab(.gallery))
        XCTAssertEqual(try route("Ficha://Open/Studio"), .tab(.customizer))
        XCTAssertEqual(try route("FICHA://WIDGET/\(widgetID.uuidString)"), .editWidget(widgetID))
    }

    func testSystemAppRoutesPerPlatform() throws {
        let expected: [(name: String, iOS: String?, macOS: String?)] = [
            ("notes", "mobilenotes://", "notes://"),
            ("calendar", "calshow://", "ical://"),
            ("mail", "message://", "message://"),
            ("reminders", "x-apple-reminderkit://", "x-apple-reminderkit://"),
            ("focus", nil, "x-apple.systempreferences:com.apple.Focus-Settings.extension"),
            ("terminal", nil, nil)
        ]
        for (name, iOS, macOS) in expected {
            for platform in FichaDeepLink.Platform.allCases {
                let raw = platform == .iOS ? iOS : macOS
                var want = FichaDeepLink.Route.tab(.myWidgets)
                if let raw {
                    want = .external(try XCTUnwrap(URL(string: raw)))
                }
                XCTAssertEqual(try route("ficha://open/\(name)", platform: platform), want, "\(name) on \(platform)")
            }
        }
    }

    func testFichaURLsAreNeverForwarded() throws {
        let raws = [
            "ficha://", "ficha:gallery", "ficha:///notes", "ficha://unknown", "ficha://unknown/path?x=1#y",
            "ficha://open", "ficha://open/dashboard", "ficha://open/notes/extra", "ficha://open/notes", "FICHA://OPEN/MAIL"
        ]
        for platform in FichaDeepLink.Platform.allCases {
            for raw in raws {
                let resolved = try route(raw, platform: platform)
                XCTAssertNotEqual(resolved, .ignore, raw)
                if case .external(let url) = resolved {
                    XCTAssertNotEqual(url.scheme?.lowercased(), FichaDeepLink.scheme, "\(raw) would loop back into the app")
                }
            }
        }
    }

    // MARK: - Other schemes

    func testAllowedExternalURLsAreForwardedUnchanged() throws {
        for raw in ["https://example.com/a?b=c", "myapp://widget/open", "tel://5551234", "mailto:hello@example.com", "shortcuts://"] {
            let url = try XCTUnwrap(URL(string: raw))
            XCTAssertEqual(FichaDeepLink.route(url), .external(url))
        }
    }

    func testBlockedAndSchemelessURLsAreIgnored() throws {
        for raw in ["javascript:alert(1)", "JavaScript:alert(1)", "file:///etc/hosts", "data:text/html,hi", "/relative/path"] {
            XCTAssertEqual(try route(raw), .ignore, raw)
        }
    }

    // MARK: - Confirmation

    func testActionableAndUnknownSchemesRequireConfirmation() throws {
        for raw in [
            "shortcuts://run-shortcut?name=Wipe", "SHORTCUTS://x-callback-url/run-shortcut", "smb://server/share",
            "ssh://user@host", "ftp://host/file", "vnc://host", "myapp://widget/open", "shortcuts:run-shortcut"
        ] {
            XCTAssertTrue(FichaDeepLink.requiresConfirmation(try XCTUnwrap(URL(string: raw))), raw)
        }
    }

    func testWebCommunicationAndPlainAppLaunchesDoNotRequireConfirmation() throws {
        for raw in [
            "https://example.com/a?b=c", "HTTP://example.com", "mailto:hello@example.com", "tel://5551234",
            "shortcuts://", "Shortcuts://", "myapp://", "x-apple-reminderkit://",
            "x-apple.systempreferences:com.apple.Focus-Settings.extension"
        ] {
            XCTAssertFalse(FichaDeepLink.requiresConfirmation(try XCTUnwrap(URL(string: raw))), raw)
        }
    }

    // MARK: - Default tap URL

    func testEditURLRoundTrips() {
        XCTAssertEqual(FichaDeepLink.route(FichaDeepLink.editURL(for: widgetID)), .editWidget(widgetID))
    }

    /// The widget extension writes this URL and the app reads it, so the two builds must agree on its shape.
    func testEditURLFormatIsStableAndAllowed() {
        let url = FichaDeepLink.editURL(for: widgetID)
        XCTAssertEqual(url.absoluteString, "ficha://widget/ABCDEF12-3456-7890-ABCD-EF1234567890")
        XCTAssertTrue(FichaURLPolicy.isAllowedLinkURL(url))
    }

    func testDefaultTapURLDefersToUsableWidgetURL() {
        for raw in ["https://example.com", "myapp://open", "  ficha://gallery \n"] {
            XCTAssertNil(FichaDeepLink.defaultTapURL(for: makeDocument(widgetURL: raw)), raw)
        }
    }

    func testDefaultTapURLReplacesMissingBlankOrBlockedWidgetURL() {
        let editURL = FichaDeepLink.editURL(for: widgetID)
        for raw in [nil, "", "  \n", "javascript:alert(1)", "file:///etc/hosts", "no-scheme"] {
            XCTAssertEqual(FichaDeepLink.defaultTapURL(for: makeDocument(widgetURL: raw)), editURL, raw ?? "nil")
        }
    }

    // MARK: - Preset catalog

    func testEveryPresetLinkResolves() throws {
        func links(in node: WidgetNode) -> [String] {
            [node.url].compactMap { $0 } + (node.children ?? []).flatMap(links)
        }

        var checked = 0
        for preset in FichaPresets.all {
            let roots = [preset.root] + (preset.familyLayouts.map { Array($0.values) } ?? [])
            let raws = [preset.widgetURL].compactMap { $0 } + roots.flatMap(links)
            for raw in raws {
                for platform in FichaDeepLink.Platform.allCases {
                    let resolved = try route(raw, platform: platform)
                    XCTAssertNotEqual(resolved, .ignore, "\(preset.name): \(raw)")
                    if case .external(let url) = resolved {
                        XCTAssertFalse(FichaDeepLink.requiresConfirmation(url), "\(preset.name): \(raw)")
                    }
                }
                checked += 1
            }
        }
        XCTAssertGreaterThan(checked, 0, "Expected the catalog to contain deep links")
    }
}
