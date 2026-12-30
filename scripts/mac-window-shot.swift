// Usage: swift mac-window-shot.swift <window owner> <out.png>
// Captures the owner's largest window and flattens it to an opaque PNG (ASC rejects alpha).
import AppKit

let owner = CommandLine.arguments[1]
let output = URL(fileURLWithPath: CommandLine.arguments[2])

let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
func area(_ window: [String: Any]) -> Double {
    let bounds = window[kCGWindowBounds as String] as? [String: Double] ?? [:]
    return (bounds["Width"] ?? 0) * (bounds["Height"] ?? 0)
}
guard let window = windows
    .filter({ $0[kCGWindowOwnerName as String] as? String == owner && $0[kCGWindowLayer as String] as? Int == 0 })
    .max(by: { area($0) < area($1) }),
    let id = window[kCGWindowNumber as String] as? Int
else { fatalError("no window owned by \(owner)") }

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
