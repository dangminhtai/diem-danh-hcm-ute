// Godot can log DD_TITLE before iOS replaces the native splash screen.
// Check for both the red tally/slash and pale lettering in a live capture.
import AppKit

guard let frame = NSBitmapImageRep(data: try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) else {
    exit(2)
}
var red = 0
var light = 0
let step = max(1, max(frame.pixelsWide, frame.pixelsHigh) / 420)
for y in stride(from: 0, to: frame.pixelsHigh, by: step) {
    for x in stride(from: 0, to: frame.pixelsWide, by: step) {
        guard let pixel = frame.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
        let r = pixel.redComponent, g = pixel.greenComponent, b = pixel.blueComponent
        if r > 0.50 && r > 1.65 * max(g,b) { red += 1 }
        if min(r,g,b) > 0.65 { light += 1 }
    }
}
print("Menu capture samples: \(red) red and \(light) light")
exit(red > 10 && light > 200 ? 0 : 1)
