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
}
