import XCTest

/// The app's tabs are a split view already. A `NavigationSplitView` inside one crashes the Mac app at launch,
/// which no package test can run; `scripts/verify-mac-launch.sh` is the real check.
final class FichaMacSplitViewGuardTests: XCTestCase {
    func testNoNavigationSplitViewIsBuiltForTheMac() throws {
        let apps = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Apps/FichaApp")
        var offenders: [String] = []
        for name in try FileManager.default.contentsOfDirectory(atPath: apps.path) where name.hasSuffix(".swift") {
            let source = try String(contentsOf: apps.appendingPathComponent(name), encoding: .utf8)
            // Follow `#if os(iOS)` / `#if os(macOS)` / `#else` far enough to know what the Mac compiles.
            var branches: [Bool] = []
            for (index, line) in source.components(separatedBy: "\n").enumerated() {
                let code = line.trimmingCharacters(in: .whitespaces)
                if code.hasPrefix("#if") {
                    branches.append(!code.hasPrefix("#if os(iOS)"))
                } else if code.hasPrefix("#else"), !branches.isEmpty {
                    branches[branches.count - 1].toggle()
                } else if code.hasPrefix("#endif"), !branches.isEmpty {
                    branches.removeLast()
                } else if !code.hasPrefix("//"), code.contains("NavigationSplitView("), !branches.contains(false) {
                    offenders.append("\(name):\(index + 1)")
                }
            }
        }
        XCTAssertEqual(offenders, [])
    }
}
