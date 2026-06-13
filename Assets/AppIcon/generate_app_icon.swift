import AppKit
import CoreGraphics
import Foundation

let outputDirectory = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? ".")
let iconsetURL = outputDirectory.appendingPathComponent("HWPFilenameFixer.iconset", isDirectory: true)
let masterURL = outputDirectory.appendingPathComponent("HWPFilenameFixer_1024.png")

try? FileManager.default.removeItem(at: iconsetURL)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let size = CGSize(width: 1024, height: 1024)
let colorSpace = CGColorSpaceCreateDeviceRGB()
let context = CGContext(
    data: nil,
    width: Int(size.width),
    height: Int(size.height),
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
)!

context.translateBy(x: 0, y: size.height)
context.scaleBy(x: 1, y: -1)

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: alpha)
}

func roundedRect(_ rect: CGRect, radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func drawLinearGradient(in rect: CGRect, colors: [CGColor], start: CGPoint, end: CGPoint) {
    let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
    context.saveGState()
    context.addPath(roundedRect(rect, radius: 210))
    context.clip()
    context.drawLinearGradient(gradient, start: start, end: end, options: [])
    context.restoreGState()
}

drawLinearGradient(
    in: CGRect(x: 44, y: 44, width: 936, height: 936),
    colors: [color(33, 113, 245), color(31, 184, 178)],
    start: CGPoint(x: 90, y: 80),
    end: CGPoint(x: 930, y: 960)
)

context.setShadow(offset: CGSize(width: 0, height: 22), blur: 42, color: color(0, 37, 91, 0.28))
context.setFillColor(color(245, 250, 255))
let documentRect = CGRect(x: 254, y: 170, width: 520, height: 680)
context.addPath(roundedRect(documentRect, radius: 64))
context.fillPath()
context.setShadow(offset: .zero, blur: 0)

context.setFillColor(color(226, 239, 255))
context.move(to: CGPoint(x: 650, y: 170))
context.addLine(to: CGPoint(x: 774, y: 294))
context.addLine(to: CGPoint(x: 650, y: 294))
context.closePath()
context.fillPath()

context.setStrokeColor(color(194, 216, 242))
context.setLineWidth(10)
context.addPath(roundedRect(documentRect.insetBy(dx: 5, dy: 5), radius: 60))
context.strokePath()

let paragraphColor = color(172, 196, 224)
context.setStrokeColor(paragraphColor)
context.setLineCap(.round)
for y in [414, 474, 534] {
    context.setLineWidth(24)
    context.move(to: CGPoint(x: 346, y: y))
    context.addLine(to: CGPoint(x: 682, y: y))
    context.strokePath()
}

context.setFillColor(color(23, 95, 210))
let badgeRect = CGRect(x: 218, y: 586, width: 588, height: 214)
context.addPath(roundedRect(badgeRect, radius: 72))
context.fillPath()

let badgeGradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [color(25, 113, 245), color(25, 162, 210)] as CFArray,
    locations: nil
)!
context.saveGState()
context.addPath(roundedRect(badgeRect, radius: 72))
context.clip()
context.drawLinearGradient(
    badgeGradient,
    start: CGPoint(x: badgeRect.minX, y: badgeRect.minY),
    end: CGPoint(x: badgeRect.maxX, y: badgeRect.maxY),
    options: []
)
context.restoreGState()

let textStyle = NSMutableParagraphStyle()
textStyle.alignment = .center
let jamoAttributes: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 84, weight: .bold),
    .foregroundColor: NSColor.white,
    .paragraphStyle: textStyle
]
let arrowAttributes: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 58, weight: .semibold),
    .foregroundColor: NSColor.white.withAlphaComponent(0.82),
    .paragraphStyle: textStyle
]
let wordAttributes: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 90, weight: .heavy),
    .foregroundColor: NSColor.white,
    .paragraphStyle: textStyle
]

NSAttributedString(string: "ㄱㅗㅏ", attributes: jamoAttributes)
    .draw(in: CGRect(x: 260, y: 636, width: 170, height: 96))
NSAttributedString(string: "→", attributes: arrowAttributes)
    .draw(in: CGRect(x: 428, y: 650, width: 82, height: 72))
NSAttributedString(string: "과", attributes: wordAttributes)
    .draw(in: CGRect(x: 508, y: 632, width: 138, height: 108))

context.setStrokeColor(color(255, 255, 255, 0.95))
context.setLineWidth(28)
context.setLineCap(.round)
context.setLineJoin(.round)
context.move(to: CGPoint(x: 622, y: 716))
context.addLine(to: CGPoint(x: 676, y: 768))
context.addLine(to: CGPoint(x: 768, y: 648))
context.strokePath()

context.setFillColor(color(255, 255, 255, 0.18))
context.addEllipse(in: CGRect(x: 142, y: 126, width: 108, height: 108))
context.fillPath()
context.setFillColor(color(255, 255, 255, 0.12))
context.addEllipse(in: CGRect(x: 798, y: 820, width: 82, height: 82))
context.fillPath()

let image = NSImage(cgImage: context.makeImage()!, size: size)

func writePNG(_ image: NSImage, to url: URL) throws {
    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let data = bitmap.representation(using: .png, properties: [:])
    else {
        throw NSError(domain: "IconGeneration", code: 1, userInfo: [NSLocalizedDescriptionKey: "PNG data could not be created"])
    }

    try data.write(to: url, options: .atomic)
}

func resizedImage(_ image: NSImage, pixels: Int) -> NSImage {
    let targetSize = NSSize(width: pixels, height: pixels)
    let resized = NSImage(size: targetSize)
    resized.lockFocus()
    NSGraphicsContext.current?.imageInterpolation = .high
    image.draw(in: NSRect(origin: .zero, size: targetSize), from: .zero, operation: .copy, fraction: 1)
    resized.unlockFocus()
    return resized
}

try writePNG(image, to: masterURL)

let iconSizes: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (name, pixels) in iconSizes {
    try writePNG(resizedImage(image, pixels: pixels), to: iconsetURL.appendingPathComponent(name))
}

print(masterURL.path)
