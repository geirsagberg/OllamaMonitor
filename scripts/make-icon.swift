// Draws the app icon as an .iconset folder. Usage: swift make-icon.swift <output.iconset>
import AppKit

let output = URL(filePath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func render(pixels: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let scale = CGFloat(pixels) / 1024
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)

    // Apple's icon grid: a 824-point rounded square centred on a 1024-point canvas.
    let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
    let shape = NSBezierPath(roundedRect: tile, xRadius: 185, yRadius: 185)
    NSGradient(
        starting: NSColor(red: 0.20, green: 0.22, blue: 0.26, alpha: 1),
        ending: NSColor(red: 0.07, green: 0.08, blue: 0.10, alpha: 1)
    )!.draw(in: shape, angle: -90)

    let configuration = NSImage.SymbolConfiguration(pointSize: 440, weight: .regular)
        .applying(.init(paletteColors: [.white]))
    let symbol = NSImage(systemSymbolName: "memorychip.fill", accessibilityDescription: nil)!
        .withSymbolConfiguration(configuration)!
    let size = symbol.size
    symbol.draw(in: NSRect(
        x: tile.midX - size.width / 2, y: tile.midY - size.height / 2,
        width: size.width, height: size.height))

    NSGraphicsContext.current = nil
    return rep.representation(using: .png, properties: [:])!
}

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 2 ? "@2x" : ""
        try render(pixels: points * scale)
            .write(to: output.appending(path: "icon_\(points)x\(points)\(suffix).png"))
    }
}
