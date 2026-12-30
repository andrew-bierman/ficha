// Usage: swift mac-window-shot.swift <pid> <out.png> | --display
// Captures the process's largest window and flattens it to an opaque PNG (ASC rejects alpha).
import AppKit

// `--display` instead of a pid resizes the runner's display, which can default to 1024x768.
if CommandLine.arguments[1] == "--display" {
    let display = CGMainDisplayID()
    if CGDisplayPixelsWide(display) < 1440 || CGDisplayPixelsHigh(display) < 932 {
        let modes = CGDisplayCopyAllDisplayModes(display, nil) as? [CGDisplayMode] ?? []
        guard let mode = modes.filter({ $0.width >= 1440 && $0.height >= 932 }).min(by: { $0.width < $1.width })
        else { fatalError("no display mode fits 1440x900: \(modes.map { "\($0.width)x\($0.height)" })") }
        // A plain mode change reverts when this process exits.
        var config: CGDisplayConfigRef?
        CGBeginDisplayConfiguration(&config)
        CGConfigureDisplayWithDisplayMode(config, display, mode, nil)
        guard CGCompleteDisplayConfiguration(config, .forSession) == .success else {
            fatalError("could not change the display mode")
        }
    }
    print("Display: \(CGDisplayPixelsWide(display))x\(CGDisplayPixelsHigh(display))")
    exit(0)
}

guard let pid = Int(CommandLine.arguments[1]) else { fatalError("bad pid") }
let output = URL(fileURLWithPath: CommandLine.arguments[2])

func largestWindow() -> (id: Int, width: Double, height: Double)? {
    let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
    return windows.compactMap { window -> (id: Int, width: Double, height: Double)? in
        guard window[kCGWindowOwnerPID as String] as? Int == pid,
              window[kCGWindowLayer as String] as? Int == 0,
              let id = window[kCGWindowNumber as String] as? Int,
              let bounds = window[kCGWindowBounds as String] as? [String: Double]
        else { return nil }
        return (id, bounds["Width"] ?? 0, bounds["Height"] ?? 0)
    }
    .max(by: { $0.width * $0.height < $1.width * $1.height })
}

var found: (id: Int, width: Double, height: Double)?
for _ in 0..<60 {
    found = largestWindow()
    if found?.width == 1440, found?.height == 900 { break }
    Thread.sleep(forTimeInterval: 1)
}
guard let window = found else { fatalError("no window for pid \(pid)") }
guard window.width == 1440, window.height == 900 else {
    fatalError("window is \(window.width)x\(window.height), expected 1440x900")
}
// Let the content settle after the resize.
Thread.sleep(forTimeInterval: 4)
let id = window.id

let capture = Process()
capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
capture.arguments = ["-x", "-o", "-l\(id)", output.path]
try capture.run()
capture.waitUntilExit()

guard let source = CGImageSourceCreateWithURL(output as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
      let context = CGContext(
          data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
          space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
      )
else { fatalError("could not read the capture") }
let rect = CGRect(x: 0, y: 0, width: image.width, height: image.height)
context.setFillColor(CGColor(gray: 0.1, alpha: 1))
context.fill(rect)
context.draw(image, in: rect)
guard let destination = CGImageDestinationCreateWithURL(output as CFURL, "public.png" as CFString, 1, nil)
else { fatalError("could not write \(output.path)") }
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
guard CGImageDestinationFinalize(destination) else { fatalError("could not write \(output.path)") }
print("Captured \(output.lastPathComponent): \(image.width)x\(image.height)")
