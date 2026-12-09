import Foundation
import IOKit.ps

/// Monitors MacBook battery state and macOS Low Power Mode to protect battery life automatically.
@MainActor
public final class PowerStateMonitor {
    public private(set) var isOnBattery: Bool = false
    public private(set) var isLowPowerMode: Bool = false

    public var onPowerStateChanged: (() -> Void)?

    private nonisolated(unsafe) var timer: Timer?
    private nonisolated(unsafe) var lowPowerObserver: NSObjectProtocol?

    public init() {
        refresh()
        lowPowerObserver = NotificationCenter.default.addObserver(
            forName: .NSProcessInfoPowerStateDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshAndNotifyIfNeeded()
            }
        }

        // Poll power source periodically (lightweight IOKit query every 10s).
        timer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshAndNotifyIfNeeded()
            }
        }
    }

    deinit {
        timer?.invalidate()
        if let lowPowerObserver {
            NotificationCenter.default.removeObserver(lowPowerObserver)
        }
    }

    public func refresh() {
        isOnBattery = Self.queryIsOnBattery()
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func refreshAndNotifyIfNeeded() {
        let oldBattery = isOnBattery
        let oldLowPower = isLowPowerMode
        refresh()
        if oldBattery != isOnBattery || oldLowPower != isLowPowerMode {
            onPowerStateChanged?()
        }
    }

    private static func queryIsOnBattery() -> Bool {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let type = IOPSGetProvidingPowerSourceType(snapshot)?.takeRetainedValue() as String? else {
            return false
        }
        return type == kIOPSBatteryPowerValue
    }
}
