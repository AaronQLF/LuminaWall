import AppKit
import MetalKit
import simd

/// High-performance Metal view rendering any stock animated wallpaper shader.
@MainActor
public final class MetalWallpaperView: NSView, MTKViewDelegate {
    private let mtkView: MTKView
    private let engine: MetalShaderEngine

    private var pipelineState: MTLRenderPipelineState?
    private var currentFragmentName: String = ""
    private var activeItem: WallpaperItem = ShaderCatalog.defaultWallpaper

    private var elapsedTime: Double = 0
    private var lastFrameTimestamp: CFTimeInterval = CACurrentMediaTime()
    private var smoothedMouse: SIMD2<Float> = SIMD2<Float>(0.5, 0.5)

    public var isDesktopSurface: Bool = false
    public var speed: Float = 1.0
    public var brightness: Float = 1.0
    public var saturation: Float = 1.0
    public var mouseReactive: Bool = true
    public var renderScale: CGFloat = 0.75 {
        didSet { updateDrawableSize() }
    }

    public var isPlaying: Bool = true {
        didSet {
            mtkView.isPaused = !isPlaying
            if isPlaying {
                lastFrameTimestamp = CACurrentMediaTime()
            }
        }
    }

    public var preferredFPS: Int = 60 {
        didSet {
            mtkView.preferredFramesPerSecond = preferredFPS
        }
    }

    public init?(frame: NSRect, engine: MetalShaderEngine? = MetalShaderEngine.shared) {
        guard let engine else { return nil }
        self.engine = engine
        self.mtkView = MTKView(frame: NSRect(origin: .zero, size: frame.size), device: engine.device)
        super.init(frame: frame)

        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor

        mtkView.autoresizingMask = [.width, .height]
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        mtkView.preferredFramesPerSecond = 60
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = false
        mtkView.autoResizeDrawable = false
        mtkView.framebufferOnly = true
        mtkView.delegate = self

        addSubview(mtkView)
        updateDrawableSize()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    public override func layout() {
        super.layout()
        mtkView.frame = bounds
        updateDrawableSize()
    }

    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateDrawableSize()
    }

    public func setWallpaper(_ item: WallpaperItem, initialTime: Float? = nil) {
        guard let fragmentName = item.shaderFunctionName else { return }
        let isNewItem = item.id != activeItem.id
        activeItem = item

        if fragmentName != currentFragmentName || pipelineState == nil {
            do {
                pipelineState = try engine.pipelineState(
                    for: fragmentName,
                    pixelFormat: mtkView.colorPixelFormat
                )
                currentFragmentName = fragmentName
            } catch {
                NSLog("LuminaWall: Failed to load shader '\(fragmentName)': \(error.localizedDescription)")
                return
            }
        }

        if let initialTime, isNewItem {
            elapsedTime = Double(initialTime)
        }
        lastFrameTimestamp = CACurrentMediaTime()
        if !isPlaying {
            mtkView.draw()
        }
    }

    public func renderSingleFrame() {
        mtkView.draw()
    }

    private func updateDrawableSize() {
        let backingScale = window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 2.0
        let effectiveScale = max(0.5, min(renderScale, 1.0)) * backingScale
        let width = max(1.0, (bounds.width * effectiveScale).rounded())
        let height = max(1.0, (bounds.height * effectiveScale).rounded())
        let targetSize = CGSize(width: width, height: height)
        if mtkView.drawableSize != targetSize {
            mtkView.drawableSize = targetSize
        }
    }

    private func updateMousePosition(dt: Float) {
        let target: SIMD2<Float>
        if mouseReactive {
            if isDesktopSurface, let screen = window?.screen ?? NSScreen.main {
                let mouseLoc = NSEvent.mouseLocation
                let frame = screen.frame
                let nx = Float((mouseLoc.x - frame.minX) / max(frame.width, 1))
                let ny = Float((mouseLoc.y - frame.minY) / max(frame.height, 1))
                target = SIMD2<Float>(min(max(nx, 0), 1), min(max(ny, 0), 1))
            } else if let window {
                let screenPoint = NSEvent.mouseLocation
                let windowPoint = window.convertPoint(fromScreen: screenPoint)
                let localPoint = convert(windowPoint, from: nil)
                if bounds.width > 1 && bounds.height > 1 && bounds.contains(localPoint) {
                    let nx = Float(localPoint.x / bounds.width)
                    let ny = Float(localPoint.y / bounds.height)
                    target = SIMD2<Float>(min(max(nx, 0), 1), min(max(ny, 0), 1))
                } else {
                    target = SIMD2<Float>(0.5, 0.5)
                }
            } else {
                target = SIMD2<Float>(0.5, 0.5)
            }
        } else {
            target = SIMD2<Float>(0.5, 0.5)
        }

        let smoothFactor = min(1.0, max(0.02, dt * 4.5))
        smoothedMouse = smoothedMouse + (target - smoothedMouse) * smoothFactor
    }

    // MARK: - MTKViewDelegate

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        // Drawable size is managed via updateDrawableSize().
    }

    public func draw(in view: MTKView) {
        guard let pipelineState,
              let renderPassDescriptor = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = engine.commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        let now = CACurrentMediaTime()
        let rawDelta = now - lastFrameTimestamp
        lastFrameTimestamp = now
        let clampedDelta = min(max(rawDelta, 0.0), 0.1)

        if isPlaying {
            elapsedTime += clampedDelta * Double(speed)
        }
        updateMousePosition(dt: Float(max(clampedDelta, 1.0 / 60.0)))

        let width = Float(max(view.drawableSize.width, 1))
        let height = Float(max(view.drawableSize.height, 1))

        var uniforms = ShaderUniforms.from(
            item: activeItem,
            time: Float(elapsedTime),
            brightness: brightness,
            saturation: saturation,
            width: width,
            height: height,
            mouse: smoothedMouse,
            speed: speed
        )

        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<ShaderUniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
