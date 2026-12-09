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
                            Text("Running on Metal GPU (\(controller.settings.targetFPS) Hz)")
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
                            Spacer()
                            Text("\(controller.settings.targetFPS) Hz")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.primary)
                        }
                        Picker("Refresh Rate", selection: $controller.settings.targetFPS) {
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
                        Text("Render Quality")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                        Picker("Render Quality", selection: $controller.settings.renderScale) {
                            Text("Eco").tag(0.5)
                            Text("Balanced").tag(0.75)
                            Text("Retina").tag(1.0)
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }

                    Divider().opacity(0.3)

                    Toggle("Mouse-Reactive Physics", isOn: $controller.settings.mouseReactive)
                        .toggleStyle(.switch)

                    if controller.settings.mouseReactive {
                        sliderRow(
                            label: "Mouse Strength",
                            valueText: String(format: "%.0f%%", controller.settings.mouseReactivity * 100),
                            value: $controller.settings.mouseReactivity,
                            range: 0.2...2.0
                        )
                    }

                    Toggle("Show on All Displays", isOn: $controller.settings.showOnAllDisplays)
                        .toggleStyle(.switch)

                    Toggle("Pause in Low Power Mode", isOn: $controller.settings.pauseOnLowPowerMode)
                        .toggleStyle(.switch)

                    Toggle("Pause on Battery Power", isOn: $controller.settings.pauseOnBattery)
                        .toggleStyle(.switch)
                }

                // Custom Video Wallpaper
                sectionCard(title: "Custom Video", icon: "film.stack") {
                    Text("Use your own looping MP4 or MOV file alongside the built-in Metal shaders.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Button {
                            controller.importCustomVideo()
                        } label: {
                            Label("Import Video…", systemImage: "plus.circle.fill")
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
