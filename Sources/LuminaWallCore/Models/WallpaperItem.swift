import Foundation

public enum WallpaperCategory: String, CaseIterable, Codable, Sendable, Identifiable {
    case space = "Space"
    case sciFi = "Sci-Fi"
    case abstract = "Abstract"
    case atmosphere = "Atmosphere"
    case minimal = "Minimal"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .space: return "sparkles"
        case .sciFi: return "cpu.fill"
        case .abstract: return "paintbrush.pointed.fill"
        case .atmosphere: return "cloud.moon.rain.fill"
        case .minimal: return "circle.lefthalf.filled"
        }
    }
}

public struct RGBColor: Codable, Hashable, Sendable {
    public let r: Double
    public let g: Double
    public let b: Double

    public init(_ r: Double, _ g: Double, _ b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }

    public var simd4: SIMD4<Float> {
        SIMD4<Float>(Float(r), Float(g), Float(b), 1.0)
    }
}

public struct WallpaperPalette: Codable, Hashable, Sendable {
    public let primary: RGBColor
    public let secondary: RGBColor
    public let tertiary: RGBColor

    public init(primary: RGBColor, secondary: RGBColor, tertiary: RGBColor) {
        self.primary = primary
        self.secondary = secondary
        self.tertiary = tertiary
    }
}

public struct ShaderThemeConfig: Codable, Hashable, Sendable {
    public let seed: Float
    public let variant: Float
    public let intensity: Float
    public let paramX: Float
    public let paramY: Float
    public let paramZ: Float
    public let paramW: Float

    public init(
        seed: Float = 0.0,
        variant: Float = 0.0,
        intensity: Float = 1.0,
        paramX: Float = 0.5,
        paramY: Float = 0.5,
        paramZ: Float = 0.5,
        paramW: Float = 0.5
    ) {
        self.seed = seed
        self.variant = variant
        self.intensity = intensity
        self.paramX = paramX
        self.paramY = paramY
        self.paramZ = paramZ
        self.paramW = paramW
    }

    public var paramsSIMD4: SIMD4<Float> {
        SIMD4<Float>(paramX, paramY, paramZ, paramW)
    }
}

public enum WallpaperSource: Codable, Hashable, Sendable {
    case shader(functionName: String)
    case video(filePath: String)
}

public struct WallpaperItem: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let subtitle: String
    public let category: WallpaperCategory
    public let source: WallpaperSource
    public let palette: WallpaperPalette
    public let theme: ShaderThemeConfig
    public let defaultSpeed: Float
    public let previewTime: Float
    public let isPro: Bool
    public let tags: [String]

    public init(
        id: String,
        name: String,
        subtitle: String,
        category: WallpaperCategory,
        source: WallpaperSource,
        palette: WallpaperPalette,
        theme: ShaderThemeConfig = ShaderThemeConfig(),
        defaultSpeed: Float = 1.0,
        previewTime: Float = 12.0,
        isPro: Bool = false,
        tags: [String] = []
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.category = category
        self.source = source
        self.palette = palette
        self.theme = theme
        self.defaultSpeed = defaultSpeed
        self.previewTime = previewTime
        self.isPro = isPro
        self.tags = tags
    }

    public var shaderFunctionName: String? {
        if case let .shader(name) = source {
            return name
        }
        return nil
    }

    public var videoURL: URL? {
        if case let .video(path) = source {
            return URL(fileURLWithPath: path)
        }
        return nil
    }
}
