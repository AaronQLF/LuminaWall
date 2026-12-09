import AppKit
import CoreGraphics
import Foundation

/// Hosts borderless wallpaper windows strictly behind desktop icons across all connected displays.
@MainActor
public final class WallpaperWindowManager {
    private final class ScreenHost {
        let window: NSWindow
        let containerView: NSView
        var metalView: MetalWallpaperView?
        var videoView: VideoWallpaperView?

        init(window: NSWindow, containerView: NSView) {
            self.window = window
            self.containerView = containerView
        }
    }

    private var hosts: [CGDirectDisplayID: ScreenHost] = [:]
    private var activeItem: WallpaperItem = ShaderCatalog.defaultWallpaper
    private var settings: WallpaperSettings = WallpaperSettings()
    private var isSystemSuspended: Bool = false

    private let powerMonitor = PowerStateMonitor()
    private nonisolated(unsafe) var workspaceObservers: [NSObjectProtocol] = []
    private nonisolated(unsafe) var screenObserver: NSObjectProtocol?

    public var onEffectivePlaybackStateChanged: ((Bool, String?) -> Void)?

    public init() {
        powerMonitor.onPowerStateChanged = { [weak self] in
            self?.applyPlaybackState()
        }
        installObservers()
    }

    deinit {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
        }
        let wsCenter = NSWorkspace.shared.notificationCenter
        for token in workspaceObservers {
            wsCenter.removeObserver(token)
        }
    }

    public func apply(item: WallpaperItem, settings: WallpaperSettings) {
        self.activeItem = item
        self.settings = settings

        if !settings.isDesktopActive {
            teardownAllWindows()
            onEffectivePlaybackStateChanged?(false, "Desktop wallpaper disabled")
            return
        }

        syncScreens()
        updateAllHostsContent()
        applyPlaybackState()
    }

    public func updateSettings(_ settings: WallpaperSettings) {
        self.settings = settings
        if !settings.isDesktopActive {
            teardownAllWindows()
            onEffectivePlaybackStateChanged?(false, "Desktop wallpaper disabled")
            return
        }
        syncScreens()
        updateAllHostsParameters()
        applyPlaybackState()
    }

    public func teardownAllWindows() {
        for host in hosts.values {
            host.metalView?.isPlaying = false
            host.videoView?.stop()
            host.window.orderOut(nil)
            host.window.close()
        }
        hosts.removeAll()
    }

    public var isEffectivelyPausedByPower: Bool {
        if settings.pauseOnBattery && powerMonitor.isOnBattery {
            return true
        }
        if settings.pauseOnLowPowerMode && powerMonitor.isLowPowerMode {
            return true
        }
        return false
    }

    public var pauseReason: String? {
        if !settings.isDesktopActive { return "Disabled" }
        if isSystemSuspended { return "Display asleep" }
        if !settings.isPlaying { return "Paused" }
        if settings.pauseOnBattery && powerMonitor.isOnBattery { return "Paused on battery" }
        if settings.pauseOnLowPowerMode && powerMonitor.isLowPowerMode { return "Paused in Low Power Mode" }
        return nil
    }

    private func installObservers() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleScreenChange()
            }
        }

        let wsCenter = NSWorkspace.shared.notificationCenter
        let pauseNotifications: [NSNotification.Name] = [
            NSWorkspace.screensDidSleepNotification,
            NSWorkspace.willSleepNotification,
            NSWorkspace.sessionDidResignActiveNotification
        ]
        let resumeNotifications: [NSNotification.Name] = [
            NSWorkspace.screensDidWakeNotification,
            NSWorkspace.didWakeNotification,
            NSWorkspace.sessionDidBecomeActiveNotification
        ]

        for name in pauseNotifications {
            let token = wsCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.isSystemSuspended = true
                    self?.applyPlaybackState()
                }
            }
            workspaceObservers.append(token)
        }

        for name in resumeNotifications {
            let token = wsCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.isSystemSuspended = false
                    self?.syncScreens()
                    self?.applyPlaybackState()
                }
            }
            workspaceObservers.append(token)
        }
    }

    private func handleScreenChange() {
        guard settings.isDesktopActive else { return }
        syncScreens()
        updateAllHostsContent()
        applyPlaybackState()
    }

    private func targetScreens() -> [NSScreen] {
        if settings.showOnAllDisplays {
            return NSScreen.screens
        }
        if let main = NSScreen.main ?? NSScreen.screens.first {
            return [main]
        }
        return []
    }

    private func syncScreens() {
        let screens = targetScreens()
        var activeIDs = Set<CGDirectDisplayID>()

        for screen in screens {
            let displayID = Self.displayID(for: screen)
            activeIDs.insert(displayID)

            if let existing = hosts[displayID] {
                if existing.window.frame != screen.frame {
                    existing.window.setFrame(screen.frame, display: true)
                    existing.containerView.frame = NSRect(origin: .zero, size: screen.frame.size)
                }
                existing.window.orderBack(nil)
            } else {
                let host = makeHost(for: screen)
                hosts[displayID] = host
                configureHostContent(host)
                host.window.orderBack(nil)
            }
        }

        let staleIDs = hosts.keys.filter { !activeIDs.contains($0) }
        for id in staleIDs {
            if let host = hosts.removeValue(forKey: id) {
                host.metalView?.isPlaying = false
                host.videoView?.stop()
                host.window.orderOut(nil)
                host.window.close()
            }
        }
    }

    private func makeHost(for screen: NSScreen) -> ScreenHost {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )

        // Placed strictly above the static desktop wallpaper and safely below desktop icons.
        let desktopLevel = Int(CGWindowLevelForKey(.desktopWindow)) + 1
        window.level = NSWindow.Level(rawValue: desktopLevel)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.ignoresMouseEvents = true
        window.isOpaque = true
        window.hasShadow = false
        window.backgroundColor = .black
        window.isReleasedWhenClosed = false
        window.canHide = false
        window.hidesOnDeactivate = false
        window.animationBehavior = .none

        let container = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
        container.autoresizingMask = [.width, .height]
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.black.cgColor
        window.contentView = container
        window.setFrame(screen.frame, display: true)

        return ScreenHost(window: window, containerView: container)
    }

    private func updateAllHostsContent() {
        for host in hosts.values {
            configureHostContent(host)
        }
    }

    private func configureHostContent(_ host: ScreenHost) {
        switch activeItem.source {
        case .shader:
            host.videoView?.stop()
            host.videoView?.removeFromSuperview()
            host.videoView = nil

            let metalView: MetalWallpaperView
            if let existing = host.metalView {
                metalView = existing
            } else if let created = MetalWallpaperView(frame: host.containerView.bounds) {
                created.autoresizingMask = [.width, .height]
                created.isDesktopSurface = true
                host.containerView.addSubview(created)
                host.metalView = created
                metalView = created
            } else {
                return
            }

            applyParameters(to: metalView)
            metalView.setWallpaper(activeItem)

        case .video(let filePath):
            host.metalView?.isPlaying = false
            host.metalView?.removeFromSuperview()
            host.metalView = nil

            let videoView: VideoWallpaperView
            if let existing = host.videoView {
                videoView = existing
            } else {
                let created = VideoWallpaperView(frame: host.containerView.bounds)
                created.autoresizingMask = [.width, .height]
                host.containerView.addSubview(created)
                host.videoView = created
                videoView = created
            }

            videoView.speed = Float(settings.speed)
            videoView.brightness = Float(settings.brightness)
            videoView.loadVideo(url: URL(fileURLWithPath: filePath))
        }
    }

    private func updateAllHostsParameters() {
        for host in hosts.values {
            if let metalView = host.metalView {
                applyParameters(to: metalView)
            }
            if let videoView = host.videoView {
                videoView.speed = Float(settings.speed)
                videoView.brightness = Float(settings.brightness)
            }
        }
    }

    private func applyParameters(to view: MetalWallpaperView) {
        view.speed = Float(settings.speed) * activeItem.defaultSpeed
        view.brightness = Float(settings.brightness)
        view.saturation = Float(settings.saturation)
        view.mouseReactive = settings.mouseReactive
        view.mouseReactivity = Float(settings.mouseReactivity)
        view.preferredFPS = settings.targetFPS
        view.renderScale = CGFloat(settings.renderScale)
    }

    private func applyPlaybackState() {
        let shouldPlay = settings.isDesktopActive
            && settings.isPlaying
            && !isSystemSuspended
            && !isEffectivelyPausedByPower

        for host in hosts.values {
            host.metalView?.isPlaying = shouldPlay
            host.videoView?.isPlaying = shouldPlay
            if !shouldPlay {
                host.metalView?.renderSingleFrame()
            }
        }
        onEffectivePlaybackStateChanged?(shouldPlay, pauseReason)
    }

    private static func displayID(for screen: NSScreen) -> CGDirectDisplayID {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        if let number = screen.deviceDescription[key] as? NSNumber {
            return CGDirectDisplayID(number.uint32Value)
        }
        return CGMainDisplayID()
    }
}
