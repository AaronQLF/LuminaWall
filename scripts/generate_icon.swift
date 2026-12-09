import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output_icns_path> [optional_preview_png]\n", stderr)
    exit(1)
}

let outputPath = URL(fileURLWithPath: CommandLine.arguments[1])
let previewPath: URL? = CommandLine.arguments.count >= 3 ? URL(fileURLWithPath: CommandLine.arguments[2]) : nil
try FileManager.default.createDirectory(at: outputPath.deletingLastPathComponent(), withIntermediateDirectories: true)

/// Renders LuminaWall's signature "Cosmic Eclipse Prism" macOS app icon at exact pixel dimensions.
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
    let w = CGFloat(pixelSize)
    let size = CGSize(width: w, height: w)
    let rect = CGRect(origin: .zero, size: size)
    let inset = rect.insetBy(dx: w * 0.06, dy: w * 0.06)
    let cornerRadius = inset.width * 0.225
    let squirclePath = CGPath(roundedRect: inset, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    let center = CGPoint(x: inset.midX, y: inset.midY)
    let colorSpace = CGColorSpaceCreateDeviceRGB()

    // Outer grounded drop shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -w * 0.022),
        blur: w * 0.042,
        color: NSColor.black.withAlphaComponent(0.55).cgColor
    )
    ctx.addPath(squirclePath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.03, 0.03, 0.05, 1.0])!)
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()

    // 1. Deep obsidian space backdrop with subtle diagonal metallic gradient
    let bgColors = [
        CGColor(colorSpace: colorSpace, components: [0.025, 0.028, 0.055, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [0.045, 0.035, 0.095, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [0.015, 0.018, 0.032, 1.0])!
    ] as CFArray
    if let bgGrad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.45, 1.0]) {
        ctx.drawLinearGradient(
            bgGrad,
            start: CGPoint(x: inset.minX, y: inset.maxY),
            end: CGPoint(x: inset.maxX, y: inset.minY),
            options: []
        )
    }

    // Helper for additive radial glow blooms
    func drawGlow(at pt: CGPoint, radius: CGFloat, rgba: [CGFloat]) {
        let colors = [
            CGColor(colorSpace: colorSpace, components: rgba)!,
            CGColor(colorSpace: colorSpace, components: [rgba[0], rgba[1], rgba[2], rgba[3] * 0.35])!,
            CGColor(colorSpace: colorSpace, components: [rgba[0], rgba[1], rgba[2], 0.0])!
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 0.45, 1.0]) {
            ctx.drawRadialGradient(grad, startCenter: pt, startRadius: 0, endCenter: pt, endRadius: radius, options: [])
        }
    }

    // 2. Ambient cosmic nebula glow behind the eclipse ring
    ctx.saveGState()
    ctx.setBlendMode(.screen)
    drawGlow(
        at: CGPoint(x: center.x - inset.width * 0.16, y: center.y + inset.height * 0.12),
        radius: inset.width * 0.50,
        rgba: [0.06, 0.78, 1.0, 0.72]
    )
    drawGlow(
        at: CGPoint(x: center.x + inset.width * 0.18, y: center.y - inset.height * 0.10),
        radius: inset.width * 0.50,
        rgba: [1.0, 0.44, 0.12, 0.75]
    )
    drawGlow(
        at: CGPoint(x: center.x + inset.width * 0.06, y: center.y + inset.height * 0.16),
        radius: inset.width * 0.42,
        rgba: [0.88, 0.18, 0.68, 0.55]
    )
    ctx.restoreGState()

    // 3. Tilted relativistic accretion / prism orbital disk (back arc: y >= 0, behind the sphere)
    let outerOrbitR = inset.width * 0.43
    let innerOrbitR = inset.width * 0.235

    let diskColors = [
        CGColor(colorSpace: colorSpace, components: [1.0, 0.96, 0.84, 0.0])!,
        CGColor(colorSpace: colorSpace, components: [1.0, 0.96, 0.88, 0.98])!,
        CGColor(colorSpace: colorSpace, components: [1.0, 0.58, 0.16, 0.92])!,
        CGColor(colorSpace: colorSpace, components: [0.95, 0.22, 0.64, 0.72])!,
        CGColor(colorSpace: colorSpace, components: [0.10, 0.84, 1.0, 0.52])!,
        CGColor(colorSpace: colorSpace, components: [0.10, 0.84, 1.0, 0.0])!
    ] as CFArray
    let diskLocations: [CGFloat] = [0.0, 0.14, 0.36, 0.62, 0.82, 1.0]

    func drawOrbitalHalf(frontHalf: Bool) {
        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: -0.34)
        let clipY: CGFloat = frontHalf ? -inset.height : 0
        ctx.clip(to: CGRect(x: -inset.width, y: clipY, width: inset.width * 2, height: inset.height))
        ctx.scaleBy(x: 1.0, y: 0.30)
        ctx.setBlendMode(.screen)
        if let grad = CGGradient(colorsSpace: colorSpace, colors: diskColors, locations: diskLocations) {
            ctx.drawRadialGradient(
                grad,
                startCenter: .zero,
                startRadius: innerOrbitR,
                endCenter: .zero,
                endRadius: outerOrbitR,
                options: []
            )
        }
        ctx.restoreGState()
    }

    drawOrbitalHalf(frontHalf: false)

    // 4. Precision glowing photon ring halo (concentric luminous eclipse rim)
    let sphereR = inset.width * 0.245
    ctx.saveGState()
    ctx.setBlendMode(.screen)
    let ringColors = [
        CGColor(colorSpace: colorSpace, components: [0.0, 0.0, 0.0, 0.0])!,
        CGColor(colorSpace: colorSpace, components: [1.0, 0.95, 0.82, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [1.0, 0.58, 0.18, 0.85])!,
        CGColor(colorSpace: colorSpace, components: [0.22, 0.80, 1.0, 0.35])!,
        CGColor(colorSpace: colorSpace, components: [0.0, 0.0, 0.0, 0.0])!
    ] as CFArray
    if let ringGrad = CGGradient(colorsSpace: colorSpace, colors: ringColors, locations: [0.68, 0.77, 0.83, 0.92, 1.0]) {
        ctx.drawRadialGradient(
            ringGrad,
            startCenter: center,
            startRadius: 0,
            endCenter: center,
            endRadius: sphereR * 1.38,
            options: []
        )
    }
    ctx.restoreGState()

    // 5. Pitch-black obsidian singularity sphere with crisp inner glass rim
    let sphereRect = CGRect(x: center.x - sphereR, y: center.y - sphereR, width: sphereR * 2, height: sphereR * 2)
    ctx.saveGState()
    ctx.addEllipse(in: sphereRect)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.012, 0.014, 0.024, 1.0])!)
    ctx.fillPath()

    // Subtle specular reflection crescent inside the obsidian sphere
    ctx.addEllipse(in: sphereRect)
    ctx.clip()
    drawGlow(
        at: CGPoint(x: center.x - sphereR * 0.45, y: center.y + sphereR * 0.52),
        radius: sphereR * 0.85,
        rgba: [0.35, 0.82, 1.0, 0.24]
    )
    ctx.restoreGState()

    // 6. Front half of the tilted luminous accretion disk crossing seamlessly IN FRONT of the dark sphere
    drawOrbitalHalf(frontHalf: true)

    // 7. Diamond-ring lens flare glint on upper-right photon rim
    ctx.saveGState()
    ctx.setBlendMode(.screen)
    let flarePt = CGPoint(x: center.x + sphereR * 0.72, y: center.y + sphereR * 0.68)
    drawGlow(at: flarePt, radius: inset.width * 0.18, rgba: [1.0, 0.92, 0.78, 0.92])
    drawGlow(at: flarePt, radius: inset.width * 0.06, rgba: [1.0, 1.0, 1.0, 1.0])

    // Razor-sharp anamorphic horizontal flare streak
    ctx.translateBy(x: flarePt.x, y: flarePt.y)
    ctx.scaleBy(x: 1.0, y: 0.10)
    drawGlow(at: .zero, radius: inset.width * 0.24, rgba: [0.85, 0.95, 1.0, 0.85])
    ctx.restoreGState()

    // 8. Fine machined metallic glass border bevel
    ctx.addPath(squirclePath)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.22])!)
    ctx.setLineWidth(max(1.0, w * 0.010))
    ctx.strokePath()

    ctx.restoreGState()
    return rep.representation(using: .png, properties: [:])
}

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
if let previewPath, let previewData = pngCache[1024] {
    try previewData.write(to: previewPath)
}
print("Generated new Cosmic Eclipse AppIcon.icns (\(icns.count) bytes) at \(outputPath.path)")
