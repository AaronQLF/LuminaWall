import AppKit
import LuminaWallCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let controller = WallpaperController()
    private var menuBarController: MenuBarController?
    private var galleryWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMainMenu()

        controller.onStateUpdated = { [weak self] in
            self?.menuBarController?.rebuildMenu()
        }

        menuBarController = MenuBarController(
            controller: controller,
            onOpenGallery: { [weak self] in
                self?.showGalleryWindow()
            },
            onQuit: {
                NSApp.terminate(nil)
            }
        )

        // Start rendering the animated wallpaper onto every connected display immediately.
        controller.startDesktopEngine()

        // Open the gallery picker window on launch (unless launched with --background).
        if !CommandLine.arguments.contains("--background") {
            showGalleryWindow()
        } else {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep the animated wallpaper + menu bar icon alive when the gallery window is closed!
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showGalleryWindow()
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        controller.shutdownDesktopEngine()
    }

    func showGalleryWindow() {
        NSApp.setActivationPolicy(.regular)

        if let existing = galleryWindow {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let contentView = GalleryWindowView(controller: controller)
        let hostingController = NSHostingController(rootView: contentView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1080, height: 720),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "LuminaWall"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentViewController = hostingController
        window.delegate = self
        window.center()
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)

        self.galleryWindow = window
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        guard let closed = notification.object as? NSWindow, closed === galleryWindow else {
            return
        }
        // Switch cleanly to menu-bar-only mode while desktop wallpaper keeps running.
        DispatchQueue.main.async {
            if self.galleryWindow?.isVisible == false {
                NSApp.setActivationPolicy(.accessory)
            }
        }
    }

    private func setupMainMenu() {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu(title: "LuminaWall")
        appMenu.addItem(withTitle: "Open Gallery", action: #selector(menuOpenGallery), keyEquivalent: "g")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Hide LuminaWall", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit LuminaWall", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        let windowMenuItem = NSMenuItem()
        mainMenu.addItem(windowMenuItem)
        let windowMenu = NSMenu(title: "Window")
        windowMenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        windowMenu.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windowMenuItem.submenu = windowMenu

        NSApp.mainMenu = mainMenu
    }

    @objc private func menuOpenGallery() {
        showGalleryWindow()
    }
}
