import AppKit
import CoreGraphics
import Foundation

/// Generates real GPU-rendered thumbnails directly from the Metal wallpaper shaders.
public actor ThumbnailGenerator {
    public static let shared = ThumbnailGenerator()

    private var cache: [String: NSImage] = [:]

    public func thumbnail(
        for item: WallpaperItem,
        size: CGSize = CGSize(width: 480, height: 270)
    ) -> NSImage? {
        if let cached = cache[item.id] {
            return cached
        }
        guard item.shaderFunctionName != nil,
              let engine = MetalShaderEngine.shared else {
            return nil
        }

        let width = max(64, Int(size.width))
        let height = max(64, Int(size.height))

        do {
            let pixels = try engine.renderOffscreen(
                item: item,
                width: width,
                height: height,
                time: item.previewTime,
                brightness: 1.0,
                saturation: 1.05
            )
            if let image = Self.makeImage(fromBGRAPixels: pixels, width: width, height: height) {
                cache[item.id] = image
                return image
            }
        } catch {
            NSLog("LuminaWall: Thumbnail generation failed for \(item.id): \(error.localizedDescription)")
        }
        return nil
    }

    public static func makeImage(fromBGRAPixels pixels: [UInt8], width: Int, height: Int) -> NSImage? {
        let bytesPerRow = width * 4
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(
            rawValue: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        )

        let data = Data(pixels)
        guard let provider = CGDataProvider(data: data as CFData),
              let cgImage = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: true,
                intent: .defaultIntent
              ) else {
            return nil
        }

        return NSImage(cgImage: cgImage, size: NSSize(width: width, height: height))
    }
}
