import Foundation

public struct WallpaperSettings: Codable, Equatable, Sendable {
    public var selectedWallpaperID: String
    public var customVideoPath: String?
    public var isPlaying: Bool
    public var speed: Double
    public var brightness: Double
    public var saturation: Double
    public var targetFPS: Int
    public var renderScale: Double
    public var mouseReactive: Bool
    public var pauseOnBattery: Bool
    public var pauseOnLowPowerMode: Bool
    public var showOnAllDisplays: Bool
    public var isDesktopActive: Bool

    public static let defaultWallpaperID = "liquid-silk"

    public init(
        selectedWallpaperID: String = WallpaperSettings.defaultWallpaperID,
        customVideoPath: String? = nil,
        isPlaying: Bool = true,
        speed: Double = 1.0,
        brightness: Double = 1.0,
        saturation: Double = 1.0,
        targetFPS: Int = 60,
        renderScale: Double = 0.75,
        mouseReactive: Bool = true,
        pauseOnBattery: Bool = false,
        pauseOnLowPowerMode: Bool = true,
        showOnAllDisplays: Bool = true,
        isDesktopActive: Bool = true
    ) {
        self.selectedWallpaperID = selectedWallpaperID
        self.customVideoPath = customVideoPath
        self.isPlaying = isPlaying
        self.speed = speed
        self.brightness = brightness
        self.saturation = saturation
        self.targetFPS = targetFPS
        self.renderScale = renderScale
        self.mouseReactive = mouseReactive
        self.pauseOnBattery = pauseOnBattery
        self.pauseOnLowPowerMode = pauseOnLowPowerMode
        self.showOnAllDisplays = showOnAllDisplays
        self.isDesktopActive = isDesktopActive
    }

    public mutating func clamped() {
        speed = min(max(speed, 0.15), 2.5)
        brightness = min(max(brightness, 0.25), 1.2)
        saturation = min(max(saturation, 0.35), 1.6)
        if ![24, 30, 60].contains(targetFPS) {
            targetFPS = 60
        }
        renderScale = min(max(renderScale, 0.5), 1.0)
    }

    public func clampedCopy() -> WallpaperSettings {
        var copy = self
        copy.clamped()
        return copy
    }
}

public final class SettingsStore: Sendable {
    private let suiteName: String?
    private let key = "com.luminawall.settings.v1"

    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    private func makeDefaults() -> UserDefaults {
        if let suiteName, let defaults = UserDefaults(suiteName: suiteName) {
            return defaults
        }
        return .standard
    }

    public func load() -> WallpaperSettings {
        let defaults = makeDefaults()
        guard let data = defaults.data(forKey: key),
              var decoded = try? JSONDecoder().decode(WallpaperSettings.self, from: data) else {
            return WallpaperSettings()
        }
        decoded.clamped()
        return decoded
    }

    public func save(_ settings: WallpaperSettings) {
        var copy = settings
        copy.clamped()
        if let data = try? JSONEncoder().encode(copy) {
            makeDefaults().set(data, forKey: key)
        }
    }
}
