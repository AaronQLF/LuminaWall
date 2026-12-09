import AppKit
import LuminaWallCore

@MainActor
final class MenuBarController: NSObject {
    private let statusItem: NSStatusItem
    private let controller: WallpaperController
    private let onOpenGallery: () -> Void
    private let onQuit: () -> Void

    init(
        controller: WallpaperController,
        onOpenGallery: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.controller = controller
        self.onOpenGallery = onOpenGallery
        self.onQuit = onQuit
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        if let button = statusItem.button {
            let image = NSImage(
                systemSymbolName: "sparkles.tv",
                accessibilityDescription: "LuminaWall"
            )
            image?.isTemplate = true
            button.image = image
            button.toolTip = "LuminaWall Animated Wallpaper"
        }

        rebuildMenu()
    }

    func rebuildMenu() {
        let menu = NSMenu()

        let activeTitle = NSMenuItem(
            title: "Active: \(controller.activeWallpaper.name)",
            action: nil,
            keyEquivalent: ""
        )
        activeTitle.isEnabled = false
        menu.addItem(activeTitle)

        if let reason = controller.statusMessage {
            let statusLine = NSMenuItem(title: "Status: \(reason)", action: nil, keyEquivalent: "")
            statusLine.isEnabled = false
            menu.addItem(statusLine)
        }

        menu.addItem(.separator())

        let galleryItem = NSMenuItem(
            title: "Open Wallpaper Gallery…",
            action: #selector(handleOpenGallery),
            keyEquivalent: "g"
        )
        galleryItem.target = self
        menu.addItem(galleryItem)

        let playPauseItem = NSMenuItem(
            title: controller.settings.isPlaying ? "Pause Animation" : "Resume Animation",
            action: #selector(handleTogglePlayback),
            keyEquivalent: "p"
        )
        playPauseItem.target = self
        menu.addItem(playPauseItem)

        let toggleDesktopItem = NSMenuItem(
            title: controller.settings.isDesktopActive ? "Hide Animated Desktop" : "Show Animated Desktop",
            action: #selector(handleToggleDesktop),
            keyEquivalent: ""
        )
        toggleDesktopItem.target = self
        menu.addItem(toggleDesktopItem)

        let shuffleItem = NSMenuItem(
            title: "Shuffle Wallpaper",
            action: #selector(handleShuffle),
            keyEquivalent: "r"
        )
        shuffleItem.target = self
        menu.addItem(shuffleItem)

        menu.addItem(.separator())

        // Stock wallpapers grouped cleanly by category
        let stockMenuItem = NSMenuItem(
            title: "Stock Wallpapers (\(controller.stockWallpapers.count))",
            action: nil,
            keyEquivalent: ""
        )
        let stockSubmenu = NSMenu()
        for category in WallpaperCategory.allCases {
            let items = controller.stockWallpapers.filter { $0.category == category }
            guard !items.isEmpty else { continue }
            let catItem = NSMenuItem(
                title: "\(category.rawValue) (\(items.count))",
                action: nil,
                keyEquivalent: ""
            )
            let catMenu = NSMenu()
            for item in items {
                let lockedPrefix = controller.isLocked(item) ? "🔒 " : ""
                let entry = NSMenuItem(
                    title: "\(lockedPrefix)\(item.name)",
                    action: #selector(handleSelectStock(_:)),
                    keyEquivalent: ""
                )
                entry.target = self
                entry.representedObject = item.id
                entry.state = (controller.activeWallpaper.id == item.id) ? .on : .off
                catMenu.addItem(entry)
            }
            catItem.submenu = catMenu
            stockSubmenu.addItem(catItem)
        }
        stockMenuItem.submenu = stockSubmenu
        menu.addItem(stockMenuItem)

        let importItem = NSMenuItem(
            title: controller.isProUnlocked ? "Import Custom Video…" : "Import Custom Video… (PRO)",
            action: #selector(handleImportVideo),
            keyEquivalent: "o"
        )
        importItem.target = self
        menu.addItem(importItem)

        if !controller.isProUnlocked {
            let upgradeItem = NSMenuItem(
                title: "Upgrade to LuminaWall Pro…",
                action: #selector(handleUpgradePro),
                keyEquivalent: ""
            )
            upgradeItem.target = self
            menu.addItem(upgradeItem)
        }

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit LuminaWall",
            action: #selector(handleQuit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func handleOpenGallery() {
        onOpenGallery()
    }

    @objc private func handleTogglePlayback() {
        controller.togglePlayback()
    }

    @objc private func handleToggleDesktop() {
        controller.toggleDesktopActive()
    }

    @objc private func handleShuffle() {
        controller.selectRandomWallpaper()
    }

    @objc private func handleSelectStock(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String,
              let item = controller.stockWallpapers.first(where: { $0.id == id }) else {
            return
        }
        if controller.isLocked(item) {
            onOpenGallery()
        }
        controller.selectWallpaper(item)
    }

    @objc private func handleUpgradePro() {
        onOpenGallery()
        controller.presentPaywall(for: .proWallpapers)
    }

    @objc private func handleImportVideo() {
        onOpenGallery()
        controller.importCustomVideo()
    }

    @objc private func handleQuit() {
        onQuit()
    }
}
