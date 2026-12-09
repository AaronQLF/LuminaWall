import Foundation

public enum ShaderCatalog {
    /// Complete library of 56 GPU-powered stock animated wallpapers across Space, Sci-Fi, Abstract, Atmosphere, and Minimal.
    public static let stockWallpapers: [WallpaperItem] = ShaderCatalogWorlds.wallpapers

    public static var defaultWallpaper: WallpaperItem {
        stockWallpapers.first(where: { $0.id == WallpaperSettings.defaultWallpaperID })
            ?? stockWallpapers[0]
    }

    public static func wallpaper(forID id: String, customVideoPath: String? = nil) -> WallpaperItem {
        if id == customVideoWallpaperID, let customVideoPath, FileManager.default.fileExists(atPath: customVideoPath) {
            return makeCustomVideoItem(path: customVideoPath)
        }
        return stockWallpapers.first(where: { $0.id == id }) ?? defaultWallpaper
    }

    public static let customVideoWallpaperID = "custom-video"

    public static func makeCustomVideoItem(path: String) -> WallpaperItem {
        let filename = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
        return WallpaperItem(
            id: customVideoWallpaperID,
            name: filename.isEmpty ? "Custom Video" : filename,
            subtitle: "Custom hardware-accelerated looping video wallpaper",
            category: .atmosphere,
            source: .video(filePath: path),
            palette: WallpaperPalette(
                primary: RGBColor(0.35, 0.62, 0.98),
                secondary: RGBColor(0.62, 0.32, 0.95),
                tertiary: RGBColor(0.12, 0.14, 0.22)
            ),
            defaultSpeed: 1.0,
            previewTime: 0.0,
            tags: ["custom", "video", "mp4", "mov"]
        )
    }
}
