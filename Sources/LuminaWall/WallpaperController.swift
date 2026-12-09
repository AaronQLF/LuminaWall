import AppKit
import Foundation
import LuminaWallCore
import Observation
import UniformTypeIdentifiers

@MainActor
@Observable
final class WallpaperController {
    var settings: WallpaperSettings {
        didSet {
            guard settings != oldValue else { return }
            let sanitized = settings.clampedCopy()
            store.save(sanitized)

            let sourceChanged = sanitized.selectedWallpaperID != oldValue.selectedWallpaperID
                || sanitized.customVideoPath != oldValue.customVideoPath
                || (sanitized.isDesktopActive && !oldValue.isDesktopActive)

            if sourceChanged {
                let item = ShaderCatalog.wallpaper(
                    forID: sanitized.selectedWallpaperID,
                    customVideoPath: sanitized.customVideoPath
                )
                windowManager.apply(item: item, settings: sanitized)
            } else {
                windowManager.updateSettings(sanitized)
            }

            if sourceChanged || sanitized.isPlaying != oldValue.isPlaying || sanitized.isDesktopActive != oldValue.isDesktopActive {
                onStateUpdated?()
            }
        }
    }

    var selectedCategory: WallpaperCategory? = nil
    var searchQuery: String = ""
    var hoveredWallpaperID: String? = nil
    private(set) var thumbnails: [String: NSImage] = [:]
    private(set) var isEffectivelyPlaying: Bool = true
    private(set) var statusMessage: String? = nil

    let stockWallpapers: [WallpaperItem] = ShaderCatalog.stockWallpapers
    @ObservationIgnored private let store = SettingsStore()
    @ObservationIgnored private let windowManager = WallpaperWindowManager()
    @ObservationIgnored private var requestedThumbnails = Set<String>()

    @ObservationIgnored var onStateUpdated: (() -> Void)?

    init() {
        let loaded = store.load()
        self.settings = loaded

        windowManager.onEffectivePlaybackStateChanged = { [weak self] playing, reason in
            guard let self else { return }
            var changed = false
            if self.isEffectivelyPlaying != playing {
                self.isEffectivelyPlaying = playing
                changed = true
            }
            if self.statusMessage != reason {
                self.statusMessage = reason
                changed = true
            }
            if changed {
                self.onStateUpdated?()
            }
        }
    }

    var activeWallpaper: WallpaperItem {
        ShaderCatalog.wallpaper(
            forID: settings.selectedWallpaperID,
            customVideoPath: settings.customVideoPath
        )
    }

    var customVideoItem: WallpaperItem? {
        guard let path = settings.customVideoPath,
              FileManager.default.fileExists(atPath: path) else {
            return nil
        }
        return ShaderCatalog.makeCustomVideoItem(path: path)
    }

    var allWallpapers: [WallpaperItem] {
        var list = stockWallpapers
        if let custom = customVideoItem {
            list.insert(custom, at: 0)
        }
        return list
    }

    var filteredWallpapers: [WallpaperItem] {
        allWallpapers.filter { item in
            let matchesCategory = selectedCategory == nil || item.category == selectedCategory
            let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesSearch = query.isEmpty
                || item.name.lowercased().contains(query)
                || item.subtitle.lowercased().contains(query)
                || item.category.rawValue.lowercased().contains(query)
                || item.tags.contains(where: { $0.lowercased().contains(query) })
            return matchesCategory && matchesSearch
        }
    }

    func count(for category: WallpaperCategory?) -> Int {
        guard let category else { return allWallpapers.count }
        return allWallpapers.filter { $0.category == category }.count
    }

    func startDesktopEngine() {
        windowManager.apply(item: activeWallpaper, settings: settings)
    }

    func ensureThumbnail(for item: WallpaperItem) {
        guard item.shaderFunctionName != nil,
              thumbnails[item.id] == nil,
              !requestedThumbnails.contains(item.id) else {
            return
        }
        requestedThumbnails.insert(item.id)
        Task { [weak self] in
            if let image = await ThumbnailGenerator.shared.thumbnail(
                for: item,
                size: CGSize(width: 384, height: 216)
            ) {
                self?.thumbnails[item.id] = image
            }
        }
    }

    func shutdownDesktopEngine() {
        windowManager.teardownAllWindows()
    }

    func selectWallpaper(_ item: WallpaperItem) {
        var updated = settings
        updated.selectedWallpaperID = item.id
        updated.isDesktopActive = true
        settings = updated
    }

    func selectRandomWallpaper() {
        let pool = filteredWallpapers.isEmpty ? stockWallpapers : filteredWallpapers
        let candidates = pool.filter { $0.id != settings.selectedWallpaperID }
        guard let next = candidates.randomElement() ?? pool.first else { return }
        selectWallpaper(next)
    }

    func selectAdjacentWallpaper(offset: Int) {
        let list = allWallpapers
        guard !list.isEmpty else { return }
        let currentIndex = list.firstIndex(where: { $0.id == activeWallpaper.id }) ?? 0
        let nextIndex = (currentIndex + offset + list.count) % list.count
        selectWallpaper(list[nextIndex])
    }

    func togglePlayback() {
        settings.isPlaying.toggle()
    }

    func toggleDesktopActive() {
        settings.isDesktopActive.toggle()
    }

    func resetVisualAdjustments() {
        var updated = settings
        updated.speed = 1.0
        updated.brightness = 1.0
        updated.saturation = 1.0
        settings = updated
    }

    func importCustomVideo() {
        let panel = NSOpenPanel()
        panel.title = "Choose Animated Video Wallpaper"
        panel.message = "Select an MP4, MOV, or M4V video file to loop seamlessly on your desktop."
        panel.allowedContentTypes = [.mpeg4Movie, .quickTimeMovie, .movie]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        if panel.runModal() == .OK, let url = panel.url {
            var updated = settings
            updated.customVideoPath = url.path
            updated.selectedWallpaperID = ShaderCatalog.customVideoWallpaperID
            updated.isDesktopActive = true
            settings = updated
        }
    }

    func clearCustomVideo() {
        var updated = settings
        updated.customVideoPath = nil
        if updated.selectedWallpaperID == ShaderCatalog.customVideoWallpaperID {
            updated.selectedWallpaperID = WallpaperSettings.defaultWallpaperID
        }
        settings = updated
    }
}
