import XCTest

/// Walks the App Review demo (launch, gallery, customize, add a widget, edit it, tap it) and
/// attaches a screenshot after each step. Simulator only.
final class DemoWalkthroughTests: XCTestCase {
    private let app = XCUIApplication()
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    override func setUp() {
        continueAfterFailure = false
    }

    private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 1.5)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func tap(_ element: XCUIElement, _ what: String, in host: XCUIApplication) {
        guard element.waitForExistence(timeout: 15) else {
            shot("missing-\(what)")
            XCTFail("\(what) not found:\n\(host.debugDescription)")
            return
        }
        element.tap()
    }

    private func button(_ label: String, in host: XCUIApplication) -> XCUIElement {
        host.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    func test1InApp() {
        app.launch()
        XCTAssertTrue(app.staticTexts["Preset Gallery"].waitForExistence(timeout: 30))
        shot("01-gallery")

        let preset = "Interactive Habit Counter (Hydration)"
        let presetSearch = app.searchFields.firstMatch
        tap(presetSearch, "preset-search", in: app)
        presetSearch.typeText("Hydration")
        tap(button("Preview theme for \(preset)", in: app), "theme-menu", in: app)
        tap(button("Sunset Coral", in: app), "theme", in: app)
        shot("02-themed-preset")
        tap(button("Use \(preset) preset", in: app), "use-preset", in: app)
        shot("03-my-widgets")

        tap(button("Customizer", in: app), "customizer-tab", in: app)
        shot("04-customizer")
        tap(button("Save", in: app), "save", in: app)
        shot("04b-saved")

        tap(button("Settings", in: app), "settings-tab", in: app)
        XCTAssertFalse(
            app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'App Group container is unavailable'")).firstMatch.exists,
            "App Group is unavailable, so widgets cannot read saved designs"
        )
        shot("05-settings")
    }

    func test2AddAndEditWidget() {
        app.launch()
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        let result = springboard.cells.containing(NSPredicate(format: "label CONTAINS 'Ficha'")).firstMatch
        // A freshly installed app can take a while to show up in the widget gallery, so look twice.
        for attempt in 1...2 {
            springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.62)).press(forDuration: 2)
            shot("06-home-edit-mode")
            tap(button("Edit", in: springboard), "edit-menu", in: springboard)
            tap(button("Add Widget", in: springboard), "add-widget-menu", in: springboard)
            let search = springboard.searchFields.firstMatch
            tap(search, "widget-search", in: springboard)
            search.typeText("Ficha")
            shot("07-widget-search")
            if result.waitForExistence(timeout: 10) || attempt == 2 { break }
            XCUIDevice.shared.press(.home)
            XCUIDevice.shared.press(.home)
            Thread.sleep(forTimeInterval: 30)
        }
        tap(result, "ficha-result", in: springboard)
        shot("08-widget-sizes")
        tap(springboard.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch, "add-widget", in: springboard)
        shot("09-widget-added")
        if button("Done", in: springboard).waitForExistence(timeout: 5) {
            button("Done", in: springboard).tap()
        }
        shot("10-home-with-widget")

        let widget = springboard.icons.matching(NSPredicate(format: "label CONTAINS 'Ficha' AND identifier CONTAINS[c] 'widget'")).firstMatch
        let fallback = springboard.icons.matching(NSPredicate(format: "label CONTAINS 'Ficha'")).firstMatch
        let target = widget.waitForExistence(timeout: 5) ? widget : fallback
        XCTAssertTrue(target.waitForExistence(timeout: 10), springboard.debugDescription)
        target.press(forDuration: 1.5)
        shot("11-widget-menu")
        tap(button("Edit Widget", in: springboard), "edit-widget", in: springboard)
        shot("12-edit-widget")
        tap(springboard.buttons.matching(NSPredicate(format: "label CONTAINS 'Minimal Clock'")).firstMatch, "widget-parameter", in: springboard)
        shot("13-design-picker")
        // Pick the copy saved in the app, not the built-in preset: only the copy proves shared storage works.
        let designSearch = springboard.searchFields.firstMatch
        tap(designSearch, "design-search", in: springboard)
        designSearch.typeText("Hydration")
        shot("13b-design-search")
        tap(springboard.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '(Hydration) Copy'")).firstMatch,
            "saved-design", in: springboard)
        shot("14-design-chosen")
        springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.93)).tap()
        Thread.sleep(forTimeInterval: 5)
        if button("Done", in: springboard).exists {
            button("Done", in: springboard).tap()
        }
        shot("15-home-hydration")

        let cup = springboard.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'cup' OR label CONTAINS[c] 'plus' OR label == 'Add'")).firstMatch
        tap(cup, "widget-button", in: springboard)
        Thread.sleep(forTimeInterval: 4)
        shot("16-after-button")

        // The widget's title area, away from its buttons, opens the app on that design.
        target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2)).tap()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 15), "tapping the widget did not open Ficha")
        shot("17-opened-from-widget")
    }
}
