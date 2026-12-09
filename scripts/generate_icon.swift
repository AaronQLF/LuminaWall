import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output_icns_path>\n", stderr)
    exit(1)
}

let outputPath = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: outputPath.deletingLastPathComponent(), withIntermediateDirectories: true)

func renderIconData(pixelSize: Int) -> Data? {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        return nil
    }
    rep.size = NSSize(width: pixelSize, height: pixelSize)

    guard let graphicsContext = NSGraphicsContext(bitmapImageRep: rep) else {
        return nil
    }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = graphicsContext
    defer { NSGraphicsContext.restoreGraphicsState() }

    let ctx = graphicsContext.cgContext
    let size = CGSize(width: pixelSize, height: pixelSize)

    let rect = CGRect(origin: .zero, size: size)
    let inset = rect.insetBy(dx: size.width * 0.06, dy: size.height * 0.06)
    let cornerRadius = inset.width * 0.225
    let squirclePath = CGPath(roundedRect: inset, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    // Soft outer drop shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -size.height * 0.025), blur: size.width * 0.045, color: NSColor.black.withAlphaComponent(0.45).cgColor)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor(red: 0.05, green: 0.06, blue: 0.14, alpha: 1.0).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()

    let colorSpace = CGColorSpaceCreateDeviceRGB()

    // Deep midnight sky background gradient
    let bgColors = [
        CGColor(colorSpace: colorSpace, components: [0.04, 0.05, 0.14, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [0.09, 0.07, 0.24, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [0.03, 0.12, 0.22, 1.0])!
    ] as CFArray
    if let bgGrad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.55, 1.0]) {
        ctx.drawLinearGradient(
            bgGrad,
            start: CGPoint(x: inset.minX, y: inset.maxY),
            end: CGPoint(x: inset.maxX, y: inset.minY),
            options: []
        )
    }

    // Glowing radial aurora / magenta-cyan blobs
    func drawGlow(center: CGPoint, radius: CGFloat, color: [CGFloat]) {
        let colors = [
            CGColor(colorSpace: colorSpace, components: color)!,
            CGColor(colorSpace: colorSpace, components: [color[0], color[1], color[2], 0.0])!
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(grad, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        }
    }

    drawGlow(
        center: CGPoint(x: inset.minX + inset.width * 0.30, y: inset.minY + inset.height * 0.62),
        radius: inset.width * 0.56,
        color: [0.08, 0.92, 0.78, 0.85]
    )
    drawGlow(
        center: CGPoint(x: inset.minX + inset.width * 0.72, y: inset.minY + inset.height * 0.44),
        radius: inset.width * 0.55,
        color: [0.92, 0.22, 0.65, 0.80]
    )
    drawGlow(
        center: CGPoint(x: inset.minX + inset.width * 0.52, y: inset.minY + inset.height * 0.25),
        radius: inset.width * 0.45,
        color: [0.35, 0.42, 1.0, 0.70]
    )

    // Flowing luminous silk ribbon curve
    ctx.saveGState()
    let ribbon = CGMutablePath()
    ribbon.move(to: CGPoint(x: inset.minX - inset.width * 0.08, y: inset.minY + inset.height * 0.34))
    ribbon.addCurve(
        to: CGPoint(x: inset.maxX + inset.width * 0.08, y: inset.minY + inset.height * 0.68),
        control1: CGPoint(x: inset.minX + inset.width * 0.34, y: inset.minY + inset.height * 0.84),
        control2: CGPoint(x: inset.minX + inset.width * 0.66, y: inset.minY + inset.height * 0.14)
    )
    ribbon.addLine(to: CGPoint(x: inset.maxX + inset.width * 0.08, y: inset.minY + inset.height * 0.48))
    ribbon.addCurve(
        to: CGPoint(x: inset.minX - inset.width * 0.08, y: inset.minY + inset.height * 0.18),
        control1: CGPoint(x: inset.minX + inset.width * 0.64, y: inset.minY + inset.height * 0.02),
        control2: CGPoint(x: inset.minX + inset.width * 0.34, y: inset.minY + inset.height * 0.66)
    )
    ribbon.closeSubpath()
    ctx.addPath(ribbon)
    ctx.clip()

    let ribbonColors = [
        CGColor(colorSpace: colorSpace, components: [0.14, 0.98, 0.78, 0.92])!,
        CGColor(colorSpace: colorSpace, components: [0.36, 0.64, 1.0, 0.92])!,
        CGColor(colorSpace: colorSpace, components: [0.98, 0.36, 0.76, 0.92])!,
        CGColor(colorSpace: colorSpace, components: [1.0, 0.82, 0.46, 0.92])!
    ] as CFArray
    if let ribGrad = CGGradient(colorsSpace: colorSpace, colors: ribbonColors, locations: [0.0, 0.35, 0.72, 1.0]) {
        ctx.drawLinearGradient(
            ribGrad,
            start: CGPoint(x: inset.minX, y: inset.minY),
            end: CGPoint(x: inset.maxX, y: inset.maxY),
            options: []
        )
    }
    ctx.restoreGState()

    // Crisp four-point star sparkles
    func drawSparkle(cx: CGFloat, cy: CGFloat, r: CGFloat) {
        let p = CGMutablePath()
        let inner = r * 0.22
        p.move(to: CGPoint(x: cx, y: cy + r))
        p.addQuadCurve(to: CGPoint(x: cx + r, y: cy), control: CGPoint(x: cx + inner, y: cy + inner))
        p.addQuadCurve(to: CGPoint(x: cx, y: cy - r), control: CGPoint(x: cx + inner, y: cy - inner))
        p.addQuadCurve(to: CGPoint(x: cx - r, y: cy), control: CGPoint(x: cx - inner, y: cy - inner))
        p.addQuadCurve(to: CGPoint(x: cx, y: cy + r), control: CGPoint(x: cx - inner, y: cy + inner))
        p.closeSubpath()
        ctx.addPath(p)
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.95).cgColor)
        ctx.fillPath()
    }

    drawSparkle(cx: inset.minX + inset.width * 0.73, cy: inset.minY + inset.height * 0.74, r: inset.width * 0.085)
    drawSparkle(cx: inset.minX + inset.width * 0.26, cy: inset.minY + inset.height * 0.78, r: inset.width * 0.042)
    drawSparkle(cx: inset.minX + inset.width * 0.82, cy: inset.minY + inset.height * 0.28, r: inset.width * 0.036)

    // Subtle glass top bevel highlight
    ctx.addPath(squirclePath)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.28).cgColor)
    ctx.setLineWidth(max(1.0, size.width * 0.012))
    ctx.strokePath()

    ctx.restoreGState()
    return rep.representation(using: .png, properties: [:])
}

// Standard Apple ICNS PNG chunks covering 1x and Retina 2x sizes (16px to 1024px)
let icnsEntries: [(String, Int)] = [
    ("icp4", 16),
    ("icp5", 32),
    ("ic11", 32),
    ("icp6", 64),
    ("ic12", 64),
    ("ic07", 128),
    ("ic13", 256),
    ("ic08", 256),
    ("ic14", 512),
    ("ic09", 512),
    ("ic10", 1024)
]

var pngCache: [Int: Data] = [:]
var body = Data()

func appendUInt32BE(_ value: UInt32, to data: inout Data) {
    var big = value.bigEndian
    withUnsafeBytes(of: &big) { data.append(contentsOf: $0) }
}

for (fourCC, px) in icnsEntries {
    let png: Data
    if let cached = pngCache[px] {
        png = cached
    } else if let rendered = renderIconData(pixelSize: px) {
        pngCache[px] = rendered
        png = rendered
    } else {
        fputs("Failed to render \(px)px icon\n", stderr)
        exit(1)
    }

    body.append(contentsOf: fourCC.utf8)
    appendUInt32BE(UInt32(8 + png.count), to: &body)
    body.append(png)
}

var icns = Data()
icns.append(contentsOf: "icns".utf8)
appendUInt32BE(UInt32(8 + body.count), to: &icns)
icns.append(body)

try icns.write(to: outputPath)
print("Generated AppIcon.icns (\(icns.count) bytes) at \(outputPath.path)")
