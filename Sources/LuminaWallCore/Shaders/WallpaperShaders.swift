import Foundation

public enum WallpaperShaders {
    public static func completeSource() -> String {
        [
            ShaderCommon.source,
            WallpaperShadersPart1.source,
            WallpaperShadersPart2.source,
            WallpaperShadersExtra.source
        ].joined(separator: "\n")
    }
}
