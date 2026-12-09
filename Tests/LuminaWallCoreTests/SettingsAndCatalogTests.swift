import Foundation
import Testing
@testable import LuminaWallCore

@Suite("Catalog & Settings Integrity")
struct SettingsAndCatalogTests {
    @Test("Stock wallpaper catalog has 56 unique wallpapers across Space, Sci-Fi, Abstract, Atmosphere, and Minimal")
    func stockCatalogIntegrity() {
        let items = ShaderCatalog.stockWallpapers
        #expect(items.count == 56)

        let ids = Set(items.map(\.id))
        #expect(ids.count == items.count)

        let names = Set(items.map(\.name))
        #expect(names.count == items.count)

        let uniqueShaders = Set(items.compactMap(\.shaderFunctionName))
        #expect(uniqueShaders.count == 13)

        for item in items {
            #expect(!item.name.isEmpty)
            #expect(!item.subtitle.isEmpty)
            #expect(!item.tags.isEmpty)
            #expect(item.defaultSpeed > 0)
        }
    }

    @Test("Settings clamp invalid values and persist round-trip")
    func settingsClampingAndPersistence() {
        let suite = "com.luminawall.tests.\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }

        let store = SettingsStore(suiteName: suite)
        let settings = WallpaperSettings(
            selectedWallpaperID: "blackhole-gargantua",
            customVideoPath: nil,
            isPlaying: false,
            speed: 99.0,
            brightness: -5.0,
            saturation: 10.0,
            targetFPS: 999,
            renderScale: 4.0,
            mouseReactive: false,
            pauseOnBattery: true,
            pauseOnLowPowerMode: false,
            showOnAllDisplays: false,
            isDesktopActive: true
        )

        store.save(settings)
        let loaded = store.load()

        let expected = settings.clampedCopy()
        #expect(loaded == expected)
        #expect(abs(loaded.speed - 2.5) < 0.001)
        #expect(abs(loaded.brightness - 0.25) < 0.001)
        #expect(abs(loaded.saturation - 1.6) < 0.001)
        #expect(loaded.targetFPS == 60)
        #expect(abs(loaded.renderScale - 1.0) < 0.001)

        // Verify high refresh rates (120Hz, 144Hz, 240Hz) persist without clamping down
        for hz in [24, 30, 60, 120, 144, 240] {
            var hi = loaded
            hi.targetFPS = hz
            store.save(hi)
            #expect(store.load().targetFPS == hz)
        }
    }

    @Test("Missing custom video falls back cleanly to default wallpaper")
    func missingCustomVideoFallsBack() {
        let resolved = ShaderCatalog.wallpaper(
            forID: ShaderCatalog.customVideoWallpaperID,
            customVideoPath: "/nonexistent/path/video.mp4"
        )
        #expect(resolved.id == ShaderCatalog.defaultWallpaper.id)
    }

    @Test("Pro license key validation and Free vs Pro feature gating")
    func proEntitlementsAndPaywallEnforcement() {
        let items = ShaderCatalog.stockWallpapers
        let freeItems = items.filter { !$0.isPro }
        let proItems = items.filter { $0.isPro }
        #expect(freeItems.count == 14)
        #expect(proItems.count == 42)

        // Every category has Free gateway wallpapers AND Pro showstoppers
        for category in WallpaperCategory.allCases {
            let catFree = freeItems.filter { $0.category == category }
            let catPro = proItems.filter { $0.category == category }
            #expect(catFree.count >= 2, "Category \(category) should have at least 2 Free wallpapers")
            #expect(catPro.count >= 3, "Category \(category) should have at least 3 Pro wallpapers")
        }

        // Signature showstopper series (Black Holes, Lightning Storms, Warp Tunnels) are 100% Pro-exclusive
        for proSeries in ["wallpaper_black_hole", "wallpaper_storm_lightning", "wallpaper_quantum_tunnel"] {
            let seriesItems = items.filter { $0.shaderFunctionName == proSeries }
            #expect(seriesItems.count == 4)
            let allPro = seriesItems.allSatisfy(\.isPro)
            #expect(allPro)
        }

        // License validator accepts generated keys and rejects tampered/malformed keys
        let validKey = ProLicenseValidator.generateKey(payload: "A7K9")
        #expect(ProLicenseValidator.isValid(validKey))
        #expect(ProLicenseValidator.isValid(validKey.lowercased()))
        #expect(!ProLicenseValidator.isValid("LUMINA-PRO-A7K9-ZZZZ"))
        #expect(!ProLicenseValidator.isValid("INVALID-KEY"))

        // Free tier enforces caps at the engine level (including 35% subtle mouse preview cap)
        let proWallpaperID = proItems[0].id
        let maxed = WallpaperSettings(
            selectedWallpaperID: proWallpaperID,
            targetFPS: 240,
            renderScale: 1.0,
            mouseReactive: true,
            mouseReactivity: 1.8,
            showOnAllDisplays: true
        )

        let freeEffective = ProEntitlementStore.effectiveSettings(maxed, isPro: false)
        #expect(freeEffective.targetFPS == 60)
        #expect(freeEffective.renderScale == 0.75)
        #expect(freeEffective.mouseReactive == true)
        #expect(abs(freeEffective.mouseReactivity - 0.35) < 0.001)
        #expect(freeEffective.showOnAllDisplays == false)
        #expect(freeEffective.selectedWallpaperID == WallpaperSettings.defaultWallpaperID)

        // Pro tier unlocks all settings untouched
        let proEffective = ProEntitlementStore.effectiveSettings(maxed, isPro: true)
        #expect(proEffective.targetFPS == 240)
        #expect(proEffective.renderScale == 1.0)
        #expect(proEffective.mouseReactive == true)
        #expect(abs(proEffective.mouseReactivity - 1.8) < 0.001)
        #expect(proEffective.showOnAllDisplays == true)
        #expect(proEffective.selectedWallpaperID == proWallpaperID)

        // Store persistence round-trip
        let suite = "com.luminawall.pro.tests.\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        let store = ProEntitlementStore(suiteName: suite)
        #expect(store.loadStatus() == .free)
        store.saveStatus(.pro(plan: .lifetime, licenseKey: validKey))
        #expect(store.loadStatus().isProUnlocked)
    }
}
