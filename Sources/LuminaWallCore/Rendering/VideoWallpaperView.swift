import AppKit
import AVFoundation
import QuartzCore

/// Hardware-accelerated seamless looping video wallpaper view (MP4 / MOV / M4V).
@MainActor
public final class VideoWallpaperView: NSView {
    private let playerLayer = AVPlayerLayer()
    private let dimmingLayer = CALayer()
    private var queuePlayer: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var currentURL: URL?

    public var speed: Float = 1.0 {
        didSet {
            if isPlaying {
                queuePlayer?.rate = speed
            }
        }
    }

    public var brightness: Float = 1.0 {
        didSet {
            let clamped = max(0.25, min(brightness, 1.0))
            dimmingLayer.opacity = Float(1.0 - clamped)
        }
    }

    public var isPlaying: Bool = true {
        didSet {
            if isPlaying {
                queuePlayer?.play()
                queuePlayer?.rate = speed
            } else {
                queuePlayer?.pause()
            }
        }
    }

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor

        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.frame = bounds
        playerLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]

        dimmingLayer.backgroundColor = NSColor.black.cgColor
        dimmingLayer.opacity = 0.0
        dimmingLayer.frame = bounds
        dimmingLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]

        layer?.addSublayer(playerLayer)
        layer?.addSublayer(dimmingLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    public override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playerLayer.frame = bounds
        dimmingLayer.frame = bounds
        CATransaction.commit()
    }

    public func loadVideo(url: URL) {
        guard currentURL != url else { return }
        stop()
        currentURL = url

        let asset = AVURLAsset(url: url)
        let templateItem = AVPlayerItem(asset: asset)
        let player = AVQueuePlayer()
        player.isMuted = true
        player.actionAtItemEnd = .none
        player.preventsDisplaySleepDuringVideoPlayback = false

        let playerLooper = AVPlayerLooper(player: player, templateItem: templateItem)
        self.queuePlayer = player
        self.looper = playerLooper
        self.playerLayer.player = player

        if isPlaying {
            player.play()
            player.rate = speed
        }
    }

    public func stop() {
        queuePlayer?.pause()
        looper?.disableLooping()
        looper = nil
        queuePlayer = nil
        playerLayer.player = nil
        currentURL = nil
    }
}
