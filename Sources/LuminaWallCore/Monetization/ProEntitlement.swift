import Foundation

public enum ProFeature: String, CaseIterable, Codable, Sendable, Identifiable {
    case proWallpapers
    case highRefreshRate
    case mousePhysics
    case retinaQuality
    case multiMonitor
    case customVideo

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .proWallpapers: return "Full 56-Wallpaper Metal Vault"
        case .highRefreshRate: return "120Hz / 144Hz / 240Hz ProMotion"
        case .mousePhysics: return "Mouse-Reactive GPU Physics"
        case .retinaQuality: return "Native Retina (100%) Sharpness"
        case .multiMonitor: return "Multi-Monitor Desktop Sync"
        case .customVideo: return "Custom MP4 / MOV Video Loops"
        }
    }

    public var subtitle: String {
        switch self {
        case .proWallpapers: return "Unlock all 42 Pro exclusives: Black Holes, Lightning Storms, Warp Tunnels & collector editions"
        case .highRefreshRate: return "Triple-buffered ultra-smooth playback up to 240 Hz"
        case .mousePhysics: return "Full 200% interactive physics (Free includes subtle 35% preview)"
        case .retinaQuality: return "Pixel-perfect full native resolution on XDR & 5K/6K displays"
        case .multiMonitor: return "Independent Metal rendering across every connected display"
        case .customVideo: return "Hardware-decoded seamless looping for your own videos"
        }
    }

    public var symbolName: String {
        switch self {
        case .proWallpapers: return "sparkles.rectangle.stack.fill"
        case .highRefreshRate: return "gauge.with.needle.fill"
        case .mousePhysics: return "cursorarrow.motionlines"
        case .retinaQuality: return "4k.tv.fill"
        case .multiMonitor: return "display.2"
        case .customVideo: return "film.stack.fill"
        }
    }
}

public enum ProPlan: String, CaseIterable, Codable, Sendable, Identifiable {
    case lifetime
    case monthly

    public var id: String { rawValue }

    public var productID: String {
        switch self {
        case .lifetime: return "com.luminawall.pro.lifetime"
        case .monthly: return "com.luminawall.pro.monthly"
        }
    }

    public var displayName: String {
        switch self {
        case .lifetime: return "Lifetime Pro"
        case .monthly: return "Monthly Pro"
        }
    }

    public var priceLabel: String {
        switch self {
        case .lifetime: return "$9.99"
        case .monthly: return "$2.99"
        }
    }

    public var billingCadence: String {
        switch self {
        case .lifetime: return "One-time purchase · Own forever"
        case .monthly: return "per month · Cancel anytime"
        }
    }

    public var badgeText: String? {
        switch self {
        case .lifetime: return "BEST VALUE"
        case .monthly: return nil
        }
    }
}

public enum ProStatus: Codable, Equatable, Sendable {
    case free
    case trial(expiresAt: Date)
    case pro(plan: ProPlan, licenseKey: String?)

    public var isProUnlocked: Bool {
        switch self {
        case .free:
            return false
        case .trial(let expiresAt):
            return expiresAt > Date()
        case .pro:
            return true
        }
    }

    public var badgeLabel: String {
        switch self {
        case .free:
            return "FREE"
        case .trial(let expiresAt):
            let days = max(1, Int(ceil(expiresAt.timeIntervalSinceNow / 86_400)))
            return "TRIAL · \(days)D"
        case .pro(let plan, _):
            return plan == .lifetime ? "PRO LIFETIME" : "PRO"
        }
    }
}

/// Validates and generates LuminaWall Pro license keys (`LUMINA-PRO-XXXX-YYYY`) using an offline checksum.
public enum ProLicenseValidator {
    private static let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

    /// Generates a deterministic valid license key for a given 4-character alphanumeric payload.
    public static func generateKey(payload: String) -> String {
        let normalized = payload.uppercased().filter { alphabet.contains($0) }
        let padded = String((normalized + "LW26").prefix(4))
        let check = checksumBlock(for: padded)
        return "LUMINA-PRO-\(padded)-\(check)"
    }

    /// Validates format and checksum of a license key (e.g. `LUMINA-PRO-A7K9-XXXX`).
    public static func isValid(_ rawKey: String) -> Bool {
        let cleaned = rawKey
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let parts = cleaned.split(separator: "-")
        guard parts.count == 4,
              parts[0] == "LUMINA",
              parts[1] == "PRO",
              parts[2].count == 4,
              parts[3].count == 4 else {
            return false
        }
        let payload = String(parts[2])
        let providedCheck = String(parts[3])
        guard payload.allSatisfy({ alphabet.contains($0) }) else {
            return false
        }
        return checksumBlock(for: payload) == providedCheck
    }

    private static func checksumBlock(for payload: String) -> String {
        var h1: UInt32 = 2166136261
        for byte in ("LWPRO2026:" + payload).utf8 {
            h1 ^= UInt32(byte)
            h1 = h1 &* 16777619
        }
        var chars: [Character] = []
        var value = h1
        let base = UInt32(alphabet.count)
        for _ in 0..<4 {
            let idx = Int(value % base)
            chars.append(alphabet[idx])
            value = (value / base) ^ (h1 >> 7)
        }
        return String(chars)
    }
}

public final class ProEntitlementStore: Sendable {
    private let suiteName: String?
    private let statusKey = "com.luminawall.pro.status.v1"
    private let trialUsedKey = "com.luminawall.pro.trialUsed.v1"

    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    private func makeDefaults() -> UserDefaults {
        if let suiteName, let defaults = UserDefaults(suiteName: suiteName) {
            return defaults
        }
        return .standard
    }

    public func loadStatus() -> ProStatus {
        guard let data = makeDefaults().data(forKey: statusKey),
              let decoded = try? JSONDecoder().decode(ProStatus.self, from: data) else {
            return .free
        }
        if case let .trial(expiresAt) = decoded, expiresAt <= Date() {
            return .free
        }
        return decoded
    }

    public func saveStatus(_ status: ProStatus) {
        if let data = try? JSONEncoder().encode(status) {
            makeDefaults().set(data, forKey: statusKey)
        }
    }

    public var hasUsedTrial: Bool {
        makeDefaults().bool(forKey: trialUsedKey)
    }

    public func markTrialUsed() {
        makeDefaults().set(true, forKey: trialUsedKey)
    }

    /// Enforces Free-tier caps when Pro is not active so the paywall is respected at the engine level.
    /// Free users still enjoy a subtle 35% taste of mouse reactivity so they can feel the physics before upgrading.
    public static func effectiveSettings(
        _ raw: WallpaperSettings,
        isPro: Bool
    ) -> WallpaperSettings {
        var effective = raw.clampedCopy()
        guard !isPro else { return effective }

        if effective.targetFPS > 60 {
            effective.targetFPS = 60
        }
        if effective.renderScale > 0.75 {
            effective.renderScale = 0.75
        }
        if effective.mouseReactive && effective.mouseReactivity > 0.35 {
            effective.mouseReactivity = 0.35
        }
        effective.showOnAllDisplays = false

        if effective.selectedWallpaperID == ShaderCatalog.customVideoWallpaperID {
            effective.selectedWallpaperID = WallpaperSettings.defaultWallpaperID
        } else {
            let item = ShaderCatalog.wallpaper(forID: effective.selectedWallpaperID)
            if item.isPro {
                effective.selectedWallpaperID = WallpaperSettings.defaultWallpaperID
            }
        }
        return effective
    }
}
