import AppKit
import LuminaWallCore
import SwiftUI

/// SwiftUI bridge hosting either a live Metal shader preview or a looping video preview.
struct LiveWallpaperPreview: NSViewRepresentable {
    let item: WallpaperItem
    let settings: WallpaperSettings
    let isPlaying: Bool

    final class ContainerView: NSView {
        var metalView: MetalWallpaperView?
        var videoView: VideoWallpaperView?
        var activeItemID: String?

        override init(frame frameRect: NSRect) {
            super.init(frame: frameRect)
            wantsLayer = true
            layer?.backgroundColor = NSColor.black.cgColor
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            nil
        }

        override func layout() {
            super.layout()
            metalView?.frame = bounds
            videoView?.frame = bounds
        }

        func update(item: WallpaperItem, settings: WallpaperSettings, isPlaying: Bool) {
            switch item.source {
            case .shader:
                videoView?.stop()
                videoView?.removeFromSuperview()
                videoView = nil

                let mv: MetalWallpaperView
                if let existing = metalView {
                    mv = existing
                } else if let created = MetalWallpaperView(frame: bounds) {
                    created.autoresizingMask = [.width, .height]
                    created.isDesktopSurface = false
                    addSubview(created)
                    metalView = created
                    mv = created
                } else {
                    return
                }

                mv.speed = Float(settings.speed) * item.defaultSpeed
                mv.brightness = Float(settings.brightness)
                mv.saturation = Float(settings.saturation)
                mv.mouseReactive = settings.mouseReactive
                mv.mouseReactivity = Float(settings.mouseReactivity)
                mv.preferredFPS = settings.targetFPS
                mv.renderScale = 1.0
                mv.isPlaying = isPlaying
                if activeItemID != item.id {
                    mv.setWallpaper(item, initialTime: item.previewTime)
                    activeItemID = item.id
                } else if !isPlaying {
                    mv.renderSingleFrame()
                }

            case .video(let path):
                metalView?.isPlaying = false
                metalView?.removeFromSuperview()
                metalView = nil

                let vv: VideoWallpaperView
                if let existing = videoView {
                    vv = existing
                } else {
                    let created = VideoWallpaperView(frame: bounds)
                    created.autoresizingMask = [.width, .height]
                    addSubview(created)
                    videoView = created
                    vv = created
                }

                vv.speed = Float(settings.speed)
                vv.brightness = Float(settings.brightness)
                vv.isPlaying = isPlaying
                if activeItemID != item.id {
                    vv.loadVideo(url: URL(fileURLWithPath: path))
                    activeItemID = item.id
                }
            }
        }
    }

    func makeNSView(context: Context) -> ContainerView {
        let view = ContainerView(frame: NSRect(x: 0, y: 0, width: 640, height: 360))
        view.update(item: item, settings: settings, isPlaying: isPlaying)
        return view
    }

    func updateNSView(_ nsView: ContainerView, context: Context) {
        nsView.update(item: item, settings: settings, isPlaying: isPlaying)
    }
}
