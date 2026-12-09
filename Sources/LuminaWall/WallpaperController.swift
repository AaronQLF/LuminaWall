import AppKit
import Foundation
import LuminaWallCore
import Observation
import UniformTypeIdentifiers

enum WallpaperTierFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case free = "Free"
    case pro = "Pro"

    var id: String { rawValue }
}

@MainActor
@Observable
final class WallpaperController {
    var settings: WallpaperSettings {
        didSet {
            guard settings != oldValue else { return }
            let effective = ProEntitlementStore.effectiveSettings(settings, isPro: isProUnlocked)
            store.save(settings.clampedCopy())

            let sourceChanged = effective.selectedWallpaperID != oldValue.selectedWallpaperID
                || effective.customVideoPath != oldValue.customVideoPath
                || (effective.isDesktopActive && !oldValue.isDesktopActive)

            if sourceChanged {
                let item = ShaderCatalog.wallpaper(
                    forID: effective.selectedWallpaperID,
                    customVideoPath: effective.customVideoPath
                )
                windowManager.apply(item: item, settings: effective)
            } else {
                windowManager.updateSettings(effective)
            }

            if sourceChanged || effective.isPlaying != oldValue.isPlaying || effective.isDesktopActive != oldValue.isDesktopActive {
                onStateUpdated?()
            }
        }
    }

    // Pro Monetization & Paywall State
    private(set) var proStatus: ProStatus
    var isPaywallPresented: Bool = false
    var paywallHighlightedFeature: ProFeature = .proWallpapers
    var paywallSelectedPlan: ProPlan = .lifetime
    var licenseKeyInput: String = ""
    var licenseFeedbackMessage: String? = nil
    var isLicenseFeedbackError: Bool = false

    // Gallery Navigation State
    var selectedCategory: WallpaperCategory? = nil
    var tierFilter: WallpaperTierFilter = .all
    var searchQuery: String = ""
    var hoveredWallpaperID: String? = nil
    /// Allows Free users to watch any locked Pro wallpaper live in the Gallery hero stage before unlocking.
    var previewingProWallpaper: WallpaperItem? = nil
    private(set) var thumbnails: [String: NSImage] = [:]
    private(set) var isEffectivelyPlaying: Bool = true
    private(set) var statusMessage: String? = nil

    let stockWallpapers: [WallpaperItem] = ShaderCatalog.stockWallpapers
    @ObservationIgnored private let store = SettingsStore()
    @ObservationIgnored private let entitlementStore = ProEntitlementStore()
    @ObservationIgnored private let windowManager = WallpaperWindowManager()
    @ObservationIgnored private var requestedThumbnails = Set<String>()

    @ObservationIgnored var onStateUpdated: (() -> Void)?

    init() {
        let status = entitlementStore.loadStatus()
        self.proStatus = status
        let loaded = store.load()
        self.settings = ProEntitlementStore.effectiveSettings(loaded, isPro: status.isProUnlocked)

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

    var isProUnlocked: Bool {
        proStatus.isProUnlocked
    }

    var canStartFreeTrial: Bool {
        !isProUnlocked && !entitlementStore.hasUsedTrial
    }

    var effectiveSettings: WallpaperSettings {
        ProEntitlementStore.effectiveSettings(settings, isPro: isProUnlocked)
    }

    var activeWallpaper: WallpaperItem {
        let eff = effectiveSettings
        return ShaderCatalog.wallpaper(
            forID: eff.selectedWallpaperID,
            customVideoPath: eff.customVideoPath
        )
    }

    /// The wallpaper displayed in the Gallery hero preview (either the live desktop wallpaper or a live Pro preview).
    var heroWallpaper: WallpaperItem {
        if let preview = previewingProWallpaper, !isProUnlocked {
            return preview
        }
        return activeWallpaper
    }

    var isPreviewingLockedPro: Bool {
        previewingProWallpaper != nil && !isProUnlocked
    }

    var heroPreviewSettings: WallpaperSettings {
        var s = effectiveSettings
        if isPreviewingLockedPro {
            // Showcase full mouse-reactive physics inside the live Pro preview stage
            s.mouseReactive = true
            s.mouseReactivity = max(s.mouseReactivity, 1.15)
        }
        return s
    }

    var customVideoItem: WallpaperItem? {
        guard isProUnlocked,
              let path = settings.customVideoPath,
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
        let filtered = allWallpapers.filter { item in
            let matchesCategory = selectedCategory == nil || item.category == selectedCategory
            let matchesTier: Bool
            switch tierFilter {
            case .all: matchesTier = true
            case .free: matchesTier = !item.isPro
            case .pro: matchesTier = item.isPro
            }
            let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesSearch = query.isEmpty
                || item.name.lowercased().contains(query)
                || item.subtitle.lowercased().contains(query)
                || item.category.rawValue.lowercased().contains(query)
                || item.tags.contains(where: { $0.lowercased().contains(query) })
            return matchesCategory && matchesTier && matchesSearch
        }
        // When browsing All on Free tier, place Free daily-drivers first so users never hit a wall of locks,
        // while keeping Pro showstoppers immediately discoverable right below.
        if tierFilter == .all && !isProUnlocked {
            let freeOnes = filtered.filter { !$0.isPro }
            let proOnes = filtered.filter { $0.isPro }
            return freeOnes + proOnes
        }
        return filtered
    }

    var freeWallpaperCount: Int {
        stockWallpapers.filter { !$0.isPro }.count
    }

    var proWallpaperCount: Int {
        stockWallpapers.filter { $0.isPro }.count
    }

    func count(for category: WallpaperCategory?) -> Int {
        guard let category else { return allWallpapers.count }
        return allWallpapers.filter { $0.category == category }.count
    }

    func isLocked(_ item: WallpaperItem) -> Bool {
        item.isPro && !isProUnlocked
    }

    // MARK: - Paywall & Entitlements

    func presentPaywall(for feature: ProFeature) {
        paywallHighlightedFeature = feature
        licenseFeedbackMessage = nil
        isLicenseFeedbackError = false
        isPaywallPresented = true
    }

    func dismissPaywall() {
        isPaywallPresented = false
    }

    func startFreeTrial() {
        guard canStartFreeTrial else { return }
        let expiry = Date().addingTimeInterval(7 * 86_400)
        entitlementStore.markTrialUsed()
        setProStatus(.trial(expiresAt: expiry))
        isPaywallPresented = false
    }

    func activateLicenseKey() {
        let trimmed = licenseKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if ProLicenseValidator.isValid(trimmed) {
            isLicenseFeedbackError = false
            licenseFeedbackMessage = "LuminaWall Pro activated!"
            setProStatus(.pro(plan: paywallSelectedPlan, licenseKey: trimmed))
            licenseKeyInput = ""
            isPaywallPresented = false
        } else {
            isLicenseFeedbackError = true
            licenseFeedbackMessage = "Invalid key. Expected format: LUMINA-PRO-XXXX-YYYY"
        }
    }

    func purchaseSelectedPlan() {
        // Opens checkout or activates via StoreKit / web store; also supports direct license entry below.
        if let checkoutURL = URL(string: "https://github.com/AaronQLF/LuminaWall#luminawall-pro") {
            NSWorkspace.shared.open(checkoutURL)
        }
        isLicenseFeedbackError = false
        licenseFeedbackMessage = "Complete checkout in browser, then paste your LUMINA-PRO key below—or start the 7-day free trial instantly."
    }

    func deactivateProToFree() {
        setProStatus(.free)
        settings = ProEntitlementStore.effectiveSettings(settings, isPro: false)
    }

    private func setProStatus(_ status: ProStatus) {
        proStatus = status
        entitlementStore.saveStatus(status)
        // If user just unlocked Pro while previewing a Pro wallpaper, apply it to their desktop automatically!
        if status.isProUnlocked, let pending = previewingProWallpaper {
            previewingProWallpaper = nil
            var updated = settings
            updated.selectedWallpaperID = pending.id
            updated.isDesktopActive = true
            updated.mouseReactive = true
            if updated.mouseReactivity < 0.8 {
                updated.mouseReactivity = 1.0
            }
            settings = updated
        } else {
            let eff = ProEntitlementStore.effectiveSettings(settings, isPro: status.isProUnlocked)
            windowManager.apply(item: activeWallpaper, settings: eff)
        }
        onStateUpdated?()
    }

    // MARK: - Desktop Engine & Selection

    func startDesktopEngine() {
        windowManager.apply(item: activeWallpaper, settings: effectiveSettings)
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
        if isLocked(item) {
            if previewingProWallpaper?.id == item.id {
                // Second click on an already-previewed Pro wallpaper opens the upgrade sheet directly
                presentPaywall(for: .proWallpapers)
            } else {
                // First click loads live animated preview in the Hero stage so users can try it!
                previewingProWallpaper = item
            }
            return
        }
        previewingProWallpaper = nil
        var updated = settings
        updated.selectedWallpaperID = item.id
        updated.isDesktopActive = true
        settings = updated
    }

    func exitProPreview() {
        previewingProWallpaper = nil
    }

    func setTargetFPS(_ hz: Int) {
        if hz > 60 && !isProUnlocked {
            presentPaywall(for: .highRefreshRate)
            return
        }
        settings.targetFPS = hz
    }

    func setRenderScale(_ scale: Double) {
        if scale > 0.75 && !isProUnlocked {
            presentPaywall(for: .retinaQuality)
            return
        }
        settings.renderScale = scale
    }

    func setMouseReactive(_ enabled: Bool) {
        settings.mouseReactive = enabled
        if enabled && !isProUnlocked && settings.mouseReactivity > 0.35 {
            settings.mouseReactivity = 0.35
        }
    }

    func setMouseReactivity(_ value: Double) {
        if value > 0.35 && !isProUnlocked {
            settings.mouseReactivity = 0.35
            presentPaywall(for: .mousePhysics)
            return
        }
        settings.mouseReactivity = value
    }

    func setShowOnAllDisplays(_ enabled: Bool) {
        if enabled && !isProUnlocked {
            presentPaywall(for: .multiMonitor)
            return
        }
        settings.showOnAllDisplays = enabled
    }

    func selectRandomWallpaper() {
        let basePool = filteredWallpapers.isEmpty ? stockWallpapers : filteredWallpapers
        let unlockedPool = basePool.filter { !isLocked($0) }
        let pool = unlockedPool.isEmpty ? stockWallpapers.filter { !$0.isPro } : unlockedPool
        let candidates = pool.filter { $0.id != activeWallpaper.id }
        guard let next = candidates.randomElement() ?? pool.first else { return }
        selectWallpaper(next)
    }

    func selectAdjacentWallpaper(offset: Int) {
        let list = allWallpapers.filter { !isLocked($0) }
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
        guard isProUnlocked else {
            presentPaywall(for: .customVideo)
            return
        }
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
