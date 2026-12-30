import CoreGraphics
import Foundation
import ImageIO

struct Manifest: Decodable {
    struct Theme: Decodable {
        let colors: [String: String]
        let images: [String: String]
    }

    let theme: Theme
}

enum PreviewError: Error {
    case missingTrace, imageCreation, imageWrite
}

struct Palette {
    let colours: [String: String]
    let trace: CGImage

    init(_ directory: URL) throws {
        let data = try Data(contentsOf: directory.appendingPathComponent("manifest.json"))
        let theme = try JSONDecoder().decode(Manifest.self, from: data).theme
        colours = theme.colors
        guard let tracePath = theme.images["theme_frame"],
              let source = CGImageSourceCreateWithURL(directory.appendingPathComponent(tracePath) as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw PreviewError.missingTrace
        }
        trace = image
    }

    func colour(_ key: String, alpha: CGFloat = 1) -> CGColor {
        let hex = UInt32(colours[key, default: "#000000"].dropFirst(), radix: 16) ?? 0
        return CGColor(
            red: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255,
            alpha: alpha
        )
    }
}

func fill(_ context: CGContext, colour: CGColor, rect: CGRect) {
    context.setFillColor(colour)
    context.fill(rect)
}

func rounded(_ context: CGContext, rect: CGRect, fill: CGColor, border: CGColor) {
    let path = CGPath(roundedRect: rect, cornerWidth: 4, cornerHeight: 4, transform: nil)
    context.setFillColor(fill)
    context.setStrokeColor(border)
    context.setLineWidth(1)
    context.addPath(path)
    context.drawPath(using: .fillStroke)
}

func stroke(_ context: CGContext, colour: CGColor, width: CGFloat = 1.5, _ points: [CGPoint]) {
    context.setStrokeColor(colour)
    context.setLineWidth(width)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.beginPath()
    context.addLines(between: points)
    context.strokePath()
}

func drawBrowser(_ context: CGContext, width: CGFloat, palette: Palette) {
    let accent = palette.colour("tab_line")
    let softInk = palette.colour("tab_background_text", alpha: 0.58)
    let compact = width < 400

    fill(context, colour: palette.colour("frame"), rect: CGRect(x: 0, y: 0, width: width, height: 41))
    fill(context, colour: palette.colour("toolbar"), rect: CGRect(x: 0, y: 41, width: width, height: 51))
    fill(context, colour: palette.colour("toolbar_bottom_separator"), rect: CGRect(x: 0, y: 40, width: width, height: 1))

    context.saveGState()
    let traceWidth = min(CGFloat(palette.trace.width), width - 15)
    context.translateBy(x: width - traceWidth - 10, y: 40)
    context.scaleBy(x: 1, y: -1)
    context.draw(palette.trace, in: CGRect(x: 0, y: 0, width: traceWidth, height: 40))
    context.restoreGState()

    let activeWidth: CGFloat = compact ? 109 : 151
    rounded(context, rect: CGRect(x: 15.5, y: 8.5, width: activeWidth, height: 25), fill: palette.colour("tab_selected"), border: accent)
    rounded(context, rect: CGRect(x: 25.5, y: 16.5, width: 9, height: 9), fill: accent, border: accent)
    stroke(context, colour: palette.colour("tab_text", alpha: 0.7), width: 2.25, [CGPoint(x: 43, y: 21), CGPoint(x: compact ? 82 : 112, y: 21)])
    let closeX = activeWidth + 4
    stroke(context, colour: accent, width: 1.25, [CGPoint(x: closeX - 2, y: 19), CGPoint(x: closeX + 2, y: 23)])
    stroke(context, colour: accent, width: 1.25, [CGPoint(x: closeX - 2, y: 23), CGPoint(x: closeX + 2, y: 19)])

    let secondary = activeWidth + 30
    context.setFillColor(palette.colour("tab_line", alpha: 0.64))
    context.fillEllipse(in: CGRect(x: secondary, y: 17, width: 8, height: 8))
    stroke(context, colour: softInk, width: 2.25, [CGPoint(x: secondary + 16, y: 21), CGPoint(x: secondary + (compact ? 59 : 84), y: 21)])
    if !compact {
        stroke(context, colour: softInk, width: 2.25, [CGPoint(x: secondary + 118, y: 21), CGPoint(x: secondary + 176, y: 21)])
    }
    let newTabX = secondary + (compact ? 80 : 209)
    stroke(context, colour: accent, [CGPoint(x: newTabX - 4, y: 21), CGPoint(x: newTabX + 4, y: 21)])
    stroke(context, colour: accent, [CGPoint(x: newTabX, y: 17), CGPoint(x: newTabX, y: 25)])

    stroke(context, colour: accent, [CGPoint(x: 24, y: 61), CGPoint(x: 19, y: 66), CGPoint(x: 24, y: 71)])
    stroke(context, colour: accent, [CGPoint(x: 19, y: 66), CGPoint(x: 31, y: 66)])
    if !compact {
        stroke(context, colour: softInk, [CGPoint(x: 47, y: 61), CGPoint(x: 52, y: 66), CGPoint(x: 47, y: 71)])
        stroke(context, colour: softInk, [CGPoint(x: 40, y: 66), CGPoint(x: 52, y: 66)])
    }
    let refreshX: CGFloat = compact ? 42 : 67
    stroke(context, colour: accent, [CGPoint(x: refreshX + 6, y: 63), CGPoint(x: refreshX + 3, y: 60), CGPoint(x: refreshX - 2, y: 60), CGPoint(x: refreshX - 6, y: 64), CGPoint(x: refreshX - 6, y: 68), CGPoint(x: refreshX - 2, y: 72), CGPoint(x: refreshX + 3, y: 72), CGPoint(x: refreshX + 6, y: 69)])
    stroke(context, colour: accent, [CGPoint(x: refreshX + 6, y: 59), CGPoint(x: refreshX + 6, y: 64), CGPoint(x: refreshX + 1, y: 64)])

    let addressX: CGFloat = compact ? 59.5 : 91.5
    let addressWidth = width - addressX - (compact ? 60 : 82)
    rounded(context, rect: CGRect(x: addressX, y: 53.5, width: addressWidth, height: 26), fill: palette.colour("toolbar_field"), border: palette.colour("toolbar_field_border"))
    context.setStrokeColor(accent)
    context.setLineWidth(1.4)
    context.strokeEllipse(in: CGRect(x: addressX + 10, y: 61, width: 7, height: 7))
    stroke(context, colour: accent, [CGPoint(x: addressX + 16, y: 67), CGPoint(x: addressX + 20, y: 71)])
    stroke(context, colour: softInk, width: 2.25, [CGPoint(x: addressX + 30, y: 66), CGPoint(x: addressX + (compact ? 94 : 143), y: 66)])

    let menuX = width - 22
    let badgeX = menuX - 26
    stroke(context, colour: accent, [CGPoint(x: badgeX, y: 60), CGPoint(x: badgeX + 5, y: 63), CGPoint(x: badgeX + 4, y: 68), CGPoint(x: badgeX, y: 72), CGPoint(x: badgeX - 4, y: 68), CGPoint(x: badgeX - 5, y: 63), CGPoint(x: badgeX, y: 60)])
    if !compact {
        let x = badgeX - 21
        stroke(context, colour: accent, [CGPoint(x: x - 5, y: 61), CGPoint(x: x + 5, y: 61), CGPoint(x: x + 5, y: 71), CGPoint(x: x - 5, y: 71), CGPoint(x: x - 5, y: 61)])
        stroke(context, colour: accent, [CGPoint(x: x - 2, y: 66), CGPoint(x: x + 2, y: 66)])
    }
    for y in [62.0, 66.0, 70.0] {
        stroke(context, colour: accent, [CGPoint(x: menuX - 6, y: y), CGPoint(x: menuX + 6, y: y)])
    }
}

func makePreview(_ palettes: [Palette], to destination: URL) throws {
    let width = 680
    let height = 92
    guard let colourSpace = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
              space: colourSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
          ) else {
        throw PreviewError.imageCreation
    }

    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 1, y: -1)
    let panelWidth = CGFloat(width) / CGFloat(palettes.count)
    for (index, palette) in palettes.enumerated() {
        context.saveGState()
        context.translateBy(x: CGFloat(index) * panelWidth, y: 0)
        context.clip(to: CGRect(x: 0, y: 0, width: panelWidth, height: CGFloat(height)))
        drawBrowser(context, width: panelWidth, palette: palette)
        context.restoreGState()
    }

    guard let image = context.makeImage(),
          let output = CGImageDestinationCreateWithURL(destination as CFURL, "public.png" as CFString, 1, nil) else {
        throw PreviewError.imageCreation
    }
    CGImageDestinationAddImage(output, image, nil)
    guard CGImageDestinationFinalize(output) else { throw PreviewError.imageWrite }
}

let releaseScript = URL(fileURLWithPath: #filePath)
let workspace = releaseScript.deletingLastPathComponent().deletingLastPathComponent()
let folder = workspace.appendingPathComponent("Signal Auto/previews", isDirectory: true)
let light = try Palette(workspace.appendingPathComponent("Signal Light", isDirectory: true))
let dark = try Palette(workspace.appendingPathComponent("Signal Dark", isDirectory: true))
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
try makePreview([light], to: folder.appendingPathComponent("light.png"))
try makePreview([dark], to: folder.appendingPathComponent("dark.png"))
try makePreview([light, dark], to: folder.appendingPathComponent("auto.png"))
