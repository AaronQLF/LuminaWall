import Foundation
import Metal
import simd

/// 128-byte 16-byte-aligned uniform block matching Metal's `ShaderUniforms` exactly.
public struct ShaderUniforms: Sendable {
    public var time: Float
    public var brightness: Float
    public var saturation: Float
    public var aspect: Float
    public var resolution: SIMD2<Float>
    public var mouse: SIMD2<Float>
    public var speed: Float
    public var seed: Float
    public var variant: Float
    public var intensity: Float
    public var colorA: SIMD4<Float>
    public var colorB: SIMD4<Float>
    public var colorC: SIMD4<Float>
    public var params: SIMD4<Float>
    /// xy = smoothed mouse velocity, z = kinetic movement energy [0..1], w = reactivity strength [0..2]
    public var mousePhysics: SIMD4<Float>

    public init(
        time: Float = 0,
        brightness: Float = 1.0,
        saturation: Float = 1.0,
        aspect: Float = 16.0 / 9.0,
        resolution: SIMD2<Float> = SIMD2<Float>(1920, 1080),
        mouse: SIMD2<Float> = SIMD2<Float>(0.5, 0.5),
        speed: Float = 1.0,
        seed: Float = 0.0,
        variant: Float = 0.0,
        intensity: Float = 1.0,
        colorA: SIMD4<Float> = SIMD4<Float>(0.2, 0.8, 0.9, 1.0),
        colorB: SIMD4<Float> = SIMD4<Float>(0.7, 0.2, 0.8, 1.0),
        colorC: SIMD4<Float> = SIMD4<Float>(0.05, 0.08, 0.18, 1.0),
        params: SIMD4<Float> = SIMD4<Float>(0.5, 0.5, 0.5, 0.5),
        mousePhysics: SIMD4<Float> = SIMD4<Float>(0.0, 0.0, 0.0, 1.0)
    ) {
        self.time = time
        self.brightness = brightness
        self.saturation = saturation
        self.aspect = aspect
        self.resolution = resolution
        self.mouse = mouse
        self.speed = speed
        self.seed = seed
        self.variant = variant
        self.intensity = intensity
        self.colorA = colorA
        self.colorB = colorB
        self.colorC = colorC
        self.params = params
        self.mousePhysics = mousePhysics
    }

    public static func from(
        item: WallpaperItem,
        time: Float,
        brightness: Float,
        saturation: Float,
        width: Float,
        height: Float,
        mouse: SIMD2<Float> = SIMD2<Float>(0.5, 0.5),
        mousePhysics: SIMD4<Float> = SIMD4<Float>(0.0, 0.0, 0.0, 1.0),
        speed: Float = 1.0
    ) -> ShaderUniforms {
        ShaderUniforms(
            time: time,
            brightness: brightness,
            saturation: saturation,
            aspect: width / max(height, 1.0),
            resolution: SIMD2<Float>(width, height),
            mouse: mouse,
            speed: speed,
            seed: item.theme.seed,
            variant: item.theme.variant,
            intensity: item.theme.intensity,
            colorA: item.palette.primary.simd4,
            colorB: item.palette.secondary.simd4,
            colorC: item.palette.tertiary.simd4,
            params: item.theme.paramsSIMD4,
            mousePhysics: mousePhysics
        )
    }
}

public enum MetalEngineError: Error, LocalizedError {
    case noMetalDevice
    case commandQueueCreationFailed
    case libraryCompilationFailed(String)
    case missingShaderFunction(String)
    case pipelineCreationFailed(String)

    public var errorDescription: String? {
        switch self {
        case .noMetalDevice:
            return "No Metal-compatible GPU was found on this Mac."
        case .commandQueueCreationFailed:
            return "Failed to create Metal command queue."
        case .libraryCompilationFailed(let message):
            return "Failed to compile Metal shaders: \(message)"
        case .missingShaderFunction(let name):
            return "Metal shader function '\(name)' was not found."
        case .pipelineCreationFailed(let message):
            return "Failed to build Metal render pipeline: \(message)"
        }
    }
}

/// Shared GPU resource manager that compiles the Metal shader library once and caches render pipelines.
public final class MetalShaderEngine: @unchecked Sendable {
    public static let shared: MetalShaderEngine? = try? MetalShaderEngine()

    public let device: MTLDevice
    public let commandQueue: MTLCommandQueue
    public let library: MTLLibrary

    private let lock = NSLock()
    private var pipelineCache: [String: MTLRenderPipelineState] = [:]

    public init(device: MTLDevice? = MTLCreateSystemDefaultDevice()) throws {
        guard let device else {
            throw MetalEngineError.noMetalDevice
        }
        guard let queue = device.makeCommandQueue() else {
            throw MetalEngineError.commandQueueCreationFailed
        }
        self.device = device
        self.commandQueue = queue

        let options = MTLCompileOptions()
        if #available(macOS 15.0, *) {
            options.mathMode = .fast
        }
        let fullSource = WallpaperShaders.completeSource()
        do {
            self.library = try device.makeLibrary(source: fullSource, options: options)
        } catch {
            throw MetalEngineError.libraryCompilationFailed(error.localizedDescription)
        }
    }

    public func pipelineState(
        for fragmentName: String,
        pixelFormat: MTLPixelFormat = .bgra8Unorm
    ) throws -> MTLRenderPipelineState {
        let cacheKey = "\(fragmentName)#\(pixelFormat.rawValue)"
        lock.lock()
        if let existing = pipelineCache[cacheKey] {
            lock.unlock()
            return existing
        }
        lock.unlock()

        guard let vertexFn = library.makeFunction(name: "fullscreen_vertex") else {
            throw MetalEngineError.missingShaderFunction("fullscreen_vertex")
        }
        guard let fragmentFn = library.makeFunction(name: fragmentName) else {
            throw MetalEngineError.missingShaderFunction(fragmentName)
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertexFn
        descriptor.fragmentFunction = fragmentFn
        descriptor.colorAttachments[0].pixelFormat = pixelFormat

        let state: MTLRenderPipelineState
        do {
            state = try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            throw MetalEngineError.pipelineCreationFailed(error.localizedDescription)
        }

        lock.lock()
        pipelineCache[cacheKey] = state
        lock.unlock()
        return state
    }

    /// Renders a single frame offscreen for any `WallpaperItem` (used for thumbnails and automated GPU verification).
    public func renderOffscreen(
        item: WallpaperItem,
        width: Int,
        height: Int,
        time: Float,
        brightness: Float = 1.0,
        saturation: Float = 1.0,
        mouse: SIMD2<Float> = SIMD2<Float>(0.5, 0.5),
        mousePhysics: SIMD4<Float> = SIMD4<Float>(0.0, 0.0, 0.0, 0.0)
    ) throws -> [UInt8] {
        guard let fragmentName = item.shaderFunctionName else {
            throw MetalEngineError.missingShaderFunction(item.id)
        }

        let textureDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: width,
            height: height,
            mipmapped: false
        )
        textureDesc.usage = [.renderTarget, .shaderRead]
        textureDesc.storageMode = .managed

        guard let texture = device.makeTexture(descriptor: textureDesc) else {
            throw MetalEngineError.pipelineCreationFailed("Failed to allocate offscreen texture")
        }

        let pipeline = try pipelineState(for: fragmentName, pixelFormat: .bgra8Unorm)

        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalEngineError.commandQueueCreationFailed
        }

        let passDesc = MTLRenderPassDescriptor()
        passDesc.colorAttachments[0].texture = texture
        passDesc.colorAttachments[0].loadAction = .clear
        passDesc.colorAttachments[0].storeAction = .store
        passDesc.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)

        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDesc) else {
            throw MetalEngineError.pipelineCreationFailed("Failed to create render command encoder")
        }

        var uniforms = ShaderUniforms.from(
            item: item,
            time: time,
            brightness: brightness,
            saturation: saturation,
            width: Float(width),
            height: Float(height),
            mouse: mouse,
            mousePhysics: mousePhysics,
            speed: item.defaultSpeed
        )

        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<ShaderUniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        if let blit = commandBuffer.makeBlitCommandEncoder() {
            blit.synchronize(resource: texture)
            blit.endEncoding()
        }

        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        texture.getBytes(
            &pixels,
            bytesPerRow: bytesPerRow,
            from: MTLRegionMake2D(0, 0, width, height),
            mipmapLevel: 0
        )
        return pixels
    }
}
