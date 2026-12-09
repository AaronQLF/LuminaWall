import Foundation
import Metal
import Testing
@testable import LuminaWallCore

@Suite("Metal Shader & GPU Verification")
struct ShaderVerificationTests {
    @Test("ShaderUniforms matches exact 112-byte Metal struct layout")
    func shaderUniformsLayout() {
        #expect(MemoryLayout<ShaderUniforms>.stride == 112)
        #expect(MemoryLayout<ShaderUniforms>.size == 112)
    }

    @Test("All 56 stock Metal wallpapers compile, render rich distinct imagery, and animate on GPU")
    func allStockWallpapersCompileRenderAndAnimate() throws {
        let device = try #require(MTLCreateSystemDefaultDevice(), "Metal GPU required")
        let engine = try MetalShaderEngine(device: device)

        let items = ShaderCatalog.stockWallpapers
        #expect(items.count == 56)

        var frameSignatures = Set<Int>()

        for item in items {
            let fnName = try #require(item.shaderFunctionName, "Stock wallpaper \(item.id) must use a Metal shader")
            _ = try engine.pipelineState(for: fnName)

            let width = 96
            let height = 54
            let frameA = try engine.renderOffscreen(
                item: item,
                width: width,
                height: height,
                time: item.previewTime
            )
            let frameB = try engine.renderOffscreen(
                item: item,
                width: width,
                height: height,
                time: item.previewTime + 1.5
            )

            #expect(frameA.count == width * height * 4)
            #expect(frameB.count == width * height * 4)

            var sumLuma = 0.0
            var sumSqLuma = 0.0
            var totalDiff = 0.0
            var allOpaque = true
            var hasher = Hasher()
            let pixelCount = width * height

            for i in 0..<pixelCount {
                let idx = i * 4
                let b = Double(frameA[idx]) / 255.0
                let g = Double(frameA[idx + 1]) / 255.0
                let r = Double(frameA[idx + 2]) / 255.0
                if frameA[idx + 3] != 255 {
                    allOpaque = false
                }
                if i % 19 == 0 {
                    hasher.combine(frameA[idx])
                    hasher.combine(frameA[idx + 1])
                    hasher.combine(frameA[idx + 2])
                }

                let luma = 0.2126 * r + 0.7152 * g + 0.0722 * b
                sumLuma += luma
                sumSqLuma += luma * luma

                let db = abs(Int(frameA[idx]) - Int(frameB[idx]))
                let dg = abs(Int(frameA[idx + 1]) - Int(frameB[idx + 1]))
                let dr = abs(Int(frameA[idx + 2]) - Int(frameB[idx + 2]))
                totalDiff += Double(dr + dg + db)
            }

            let meanLuma = sumLuma / Double(pixelCount)
            let variance = max(0.0, (sumSqLuma / Double(pixelCount)) - (meanLuma * meanLuma))
            let stdDev = sqrt(variance)
            let meanChannelDiff = totalDiff / Double(pixelCount * 3)

            #expect(allOpaque, "Wallpaper '\(item.id)' produced non-opaque alpha")
            #expect(meanLuma > 0.018, "Wallpaper '\(item.id)' rendered too dark (meanLuma=\(meanLuma))")
            #expect(stdDev > 0.012, "Wallpaper '\(item.id)' rendered nearly flat (stdDev=\(stdDev))")
            #expect(meanChannelDiff > 0.15, "Wallpaper '\(item.id)' did not animate visibly (diff=\(meanChannelDiff))")

            let inserted = frameSignatures.insert(hasher.finalize()).inserted
            #expect(inserted, "Wallpaper '\(item.id)' rendered identically to another wallpaper")

            let image = ThumbnailGenerator.makeImage(fromBGRAPixels: frameA, width: width, height: height)
            #expect(image != nil, "Thumbnail conversion failed for \(item.id)")
        }
    }
}
