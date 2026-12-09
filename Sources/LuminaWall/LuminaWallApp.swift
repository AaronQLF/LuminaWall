import AppKit
import Foundation
import LuminaWallCore

@main
struct LuminaWallApp {
    @MainActor
    static func main() {
        let args = CommandLine.arguments
        if let idx = args.firstIndex(of: "--export-previews"), idx + 1 < args.count {
            let outputDir = URL(fileURLWithPath: args[idx + 1])
            exportPreviews(to: outputDir)
            return
        }
        if args.contains("--smoke-test-switching") {
            runSwitchingSmokeTest()
            return
        }

        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }

    @MainActor
    private static func runSwitchingSmokeTest() {
        let controller = WallpaperController()
        let originalSettings = controller.settings
        let originalStatus = controller.proStatus
        defer {
            if !originalStatus.isProUnlocked {
                controller.deactivateProToFree()
            }
            controller.settings = originalSettings
            controller.shutdownDesktopEngine()
        }

        // Verify Free live Pro preview + paywall triggers cleanly on locked features
        if !controller.isProUnlocked {
            if let blackHole = controller.stockWallpapers.first(where: { $0.id == "blackhole-gargantua" }) {
                controller.selectWallpaper(blackHole)
                assert(controller.isPreviewingLockedPro && controller.heroWallpaper.id == blackHole.id)
                assert(controller.activeWallpaper.id != blackHole.id)
                // Second click triggers paywall
                controller.selectWallpaper(blackHole)
                assert(controller.isPaywallPresented && controller.paywallHighlightedFeature == .proWallpapers)
                controller.dismissPaywall()
            }

            controller.setTargetFPS(240)
            assert(controller.isPaywallPresented && controller.paywallHighlightedFeature == .highRefreshRate)
            controller.dismissPaywall()

            // Activate via generated license key — auto-applies the previewed Pro wallpaper!
            controller.licenseKeyInput = ProLicenseValidator.generateKey(payload: "SMKE")
            controller.activateLicenseKey()
            assert(controller.isProUnlocked)
            assert(controller.activeWallpaper.id == "blackhole-gargantua")
        }

        // Exercise switching across all 56 stock wallpapers and every interactive control
        for item in controller.stockWallpapers {
            controller.selectWallpaper(item)
            assert(controller.activeWallpaper.id == item.id)
        }
        controller.togglePlayback()
        controller.togglePlayback()
        controller.settings.speed = 1.75
        controller.settings.brightness = 0.85
        controller.settings.saturation = 1.2
        controller.setTargetFPS(240)
        controller.setTargetFPS(144)
        controller.setTargetFPS(120)
        controller.setRenderScale(1.0)
        controller.setMouseReactive(true)
        controller.selectRandomWallpaper()
        controller.selectAdjacentWallpaper(offset: 1)
        controller.selectAdjacentWallpaper(offset: -1)
        controller.toggleDesktopActive()
        controller.toggleDesktopActive()
        controller.resetVisualAdjustments()
        print("Smoke test passed: verified paywall gating + switched across \(controller.stockWallpapers.count) wallpapers and 240Hz controls cleanly.")
    }

    @MainActor
    private static func exportPreviews(to dir: URL) {
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let engine = try MetalShaderEngine()

            let showcaseIDs = [
                "liquid-silk",
                "liquid-silk-rosegold",
                "cosmos-nebula",
                "cosmos-carina-gold",
                "cyberpunk-rain",
                "rain-lofi-cafe",
                "solar-corona",
                "solar-blue-supergiant",
                "zen-ink",
                "synthwave-horizon",
                "prism-caustics",
                "ember-drift",
                "digital-rain",
                "blackhole-gargantua",
                "storm-midnight-supercell",
                "warp-hyperspace",
                "mandala-celestial-gold",
                "mandala-neon-lotus"
            ]
            let showcase = showcaseIDs.compactMap { id in
                ShaderCatalog.stockWallpapers.first(where: { $0.id == id })
            }

            let tileW = 420
            let tileH = 236
            let cols = 4
            let rows = (showcase.count + cols - 1) / cols
            let sheetW = cols * tileW
            let sheetH = rows * tileH

            let sheetImage = NSImage(size: NSSize(width: sheetW, height: sheetH))
            sheetImage.lockFocus()
            NSColor.black.setFill()
            NSRect(x: 0, y: 0, width: sheetW, height: sheetH).fill()

            for (index, item) in showcase.enumerated() {
                let pixels = try engine.renderOffscreen(
                    item: item,
                    width: tileW,
                    height: tileH,
                    time: item.previewTime,
                    brightness: 1.0,
                    saturation: 1.05
                )
                guard let img = ThumbnailGenerator.makeImage(fromBGRAPixels: pixels, width: tileW, height: tileH) else {
                    continue
                }

                let col = index % cols
                let row = (rows - 1) - (index / cols)
                let rect = NSRect(x: col * tileW, y: row * tileH, width: tileW, height: tileH)
                img.draw(in: rect)

                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.systemFont(ofSize: 15, weight: .bold),
                    .foregroundColor: NSColor.white
                ]
                let labelRect = NSRect(x: rect.minX + 10, y: rect.minY + 8, width: rect.width - 20, height: 22)
                NSColor.black.withAlphaComponent(0.58).setFill()
                NSBezierPath(roundedRect: labelRect.insetBy(dx: -5, dy: -3), xRadius: 5, yRadius: 5).fill()
                item.name.draw(in: labelRect, withAttributes: attrs)
            }

            sheetImage.unlockFocus()
            if let tiff = sheetImage.tiffRepresentation,
               let rep = NSBitmapImageRep(data: tiff),
               let png = rep.representation(using: .png, properties: [:]) {
                try png.write(to: dir.appendingPathComponent("showcase_sheet.png"))
            }
            print("Exported \(showcase.count)-tile showcase_sheet.png (catalog total: \(ShaderCatalog.stockWallpapers.count)) to \(dir.path)")
        } catch {
            fputs("Failed to export previews: \(error)\n", stderr)
            exit(1)
        }
    }
}
