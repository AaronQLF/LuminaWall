import AppKit
import LuminaWallCore
import SwiftUI

struct InspectorPanelView: View {
    @Bindable var controller: WallpaperController

    private var maxDisplayRefreshRate: Int {
        NSScreen.screens.map(\.maximumFramesPerSecond).max() ?? 60
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Status & Master Toggle
                sectionCard(title: "Desktop Engine", icon: "display") {
                    Toggle("Enable Animated Desktop", isOn: $controller.settings.isDesktopActive)
                        .toggleStyle(.switch)

                    Toggle("Animate Playback", isOn: $controller.settings.isPlaying)
                        .toggleStyle(.switch)
                        .disabled(!controller.settings.isDesktopActive)

                    if let reason = controller.statusMessage {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.orange)
                                .frame(width: 7, height: 7)
                            Text(reason)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 2)
                    } else {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 7, height: 7)
                            Text("Running on Metal GPU (\(controller.effectiveSettings.targetFPS) Hz)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 2)
                    }
                }

                // Visual Tuning
                sectionCard(title: "Appearance", icon: "slider.horizontal.3") {
                    sliderRow(
                        label: "Speed",
                        valueText: String(format: "%.2fx", controller.settings.speed),
                        value: $controller.settings.speed,
                        range: 0.2...2.2
                    )

                    sliderRow(
                        label: "Brightness",
                        valueText: "\(Int(controller.settings.brightness * 100))%",
                        value: $controller.settings.brightness,
                        range: 0.3...1.15
                    )

                    sliderRow(
                        label: "Vibrance",
                        valueText: "\(Int(controller.settings.saturation * 100))%",
                        value: $controller.settings.saturation,
                        range: 0.4...1.5
                    )

                    HStack {
                        Spacer()
                        Button("Reset Look") {
                            controller.resetVisualAdjustments()
                        }
                        .buttonStyle(.link)
                        .font(.system(size: 11))
                    }
                }

                // Performance & Displays
                sectionCard(title: "Performance & Power", icon: "bolt.fill") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Refresh Rate")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                            if !controller.isProUnlocked {
                                proBadge("120–240Hz PRO")
                            }
                            Spacer()
                            Text("\(controller.effectiveSettings.targetFPS) Hz")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.primary)
                        }
                        Picker(
                            "Refresh Rate",
                            selection: Binding(
                                get: { controller.effectiveSettings.targetFPS },
                                set: { controller.setTargetFPS($0) }
                            )
                        ) {
                            ForEach(WallpaperSettings.supportedRefreshRates, id: \.self) { hz in
                                Text("\(hz)").tag(hz)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()

                        Text("Display max: \(maxDisplayRefreshRate) Hz")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Render Quality")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                            if !controller.isProUnlocked {
                                proBadge("Retina PRO")
                            }
                        }
                        Picker(
                            "Render Quality",
                            selection: Binding(
                                get: { controller.effectiveSettings.renderScale },
                                set: { controller.setRenderScale($0) }
                            )
                        ) {
                            Text("Eco").tag(0.5)
                            Text("Balanced").tag(0.75)
                            Text("Retina").tag(1.0)
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }

                    Divider().opacity(0.3)

                    HStack {
                        Toggle(
                            "Mouse-Reactive Physics",
                            isOn: Binding(
                                get: { controller.effectiveSettings.mouseReactive },
                                set: { controller.setMouseReactive($0) }
                            )
                        )
                        .toggleStyle(.switch)
                        if !controller.isProUnlocked {
                            proBadge("35% FREE")
                        }
                    }

                    if controller.effectiveSettings.mouseReactive {
                        sliderRow(
                            label: controller.isProUnlocked ? "Mouse Strength" : "Mouse Strength (35%+ PRO)",
                            valueText: String(format: "%.0f%%", controller.effectiveSettings.mouseReactivity * 100),
                            value: Binding(
                                get: { controller.effectiveSettings.mouseReactivity },
                                set: { controller.setMouseReactivity($0) }
                            ),
                            range: 0.2...2.0
                        )
                    }

                    HStack {
                        Toggle(
                            "Show on All Displays",
                            isOn: Binding(
                                get: { controller.effectiveSettings.showOnAllDisplays },
                                set: { controller.setShowOnAllDisplays($0) }
                            )
                        )
                        .toggleStyle(.switch)
                        if !controller.isProUnlocked {
                            proBadge("PRO")
                        }
                    }

                    Toggle("Pause in Low Power Mode", isOn: $controller.settings.pauseOnLowPowerMode)
                        .toggleStyle(.switch)

                    Toggle("Pause on Battery Power", isOn: $controller.settings.pauseOnBattery)
                        .toggleStyle(.switch)
                }

                // Custom Video Wallpaper
                sectionCard(title: "Custom Video", icon: "film.stack") {
                    HStack {
                        Text("Loop your own MP4 or MOV files seamlessly.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                        Spacer()
                        if !controller.isProUnlocked {
                            proBadge("PRO")
                        }
                    }

                    HStack(spacing: 8) {
                        Button {
                            controller.importCustomVideo()
                        } label: {
                            Label(
                                controller.isProUnlocked ? "Import Video…" : "Unlock Video Import",
                                systemImage: controller.isProUnlocked ? "plus.circle.fill" : "crown.fill"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)

                        if controller.customVideoItem != nil {
                            Button(role: .destructive) {
                                controller.clearCustomVideo()
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .help("Remove custom video")
                        }
                    }
                }

                // Pro Tier Status Card
                sectionCard(title: "LuminaWall Plan", icon: "crown.fill") {
                    HStack {
                        Text(controller.proStatus.badgeLabel)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(controller.isProUnlocked ? Color.yellow : Color.secondary)
                        Spacer()
                        if controller.isProUnlocked {
                            Button("Switch to Free") {
                                controller.deactivateProToFree()
                            }
                            .buttonStyle(.link)
                            .font(.system(size: 11))
                        } else {
                            Button("Upgrade") {
                                controller.presentPaywall(for: .proWallpapers)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.mini)
                        }
                    }
                }
            }
            .padding(16)
        }
        .frame(width: 280)
        .background(.ultraThinMaterial)
    }

    @ViewBuilder
    private func sectionCard<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.primary)

            content()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func proBadge(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 8.5, weight: .heavy))
            .foregroundStyle(.black)
            .padding(.horizontal, 5)
            .padding(.vertical, 1.5)
            .background(Color.yellow, in: Capsule())
    }

    @ViewBuilder
    private func sliderRow(
        label: String,
        valueText: String,
        value: Binding<Double>,
        range: ClosedRange<Double>
    ) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(valueText)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.primary)
            }
            Slider(value: value, in: range)
                .controlSize(.small)
        }
    }
}
