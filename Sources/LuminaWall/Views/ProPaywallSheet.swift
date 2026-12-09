import LuminaWallCore
import SwiftUI

struct ProPaywallSheet: View {
    @Bindable var controller: WallpaperController

    var body: some View {
        VStack(spacing: 0) {
            // Live Metal hero header
            ZStack(alignment: .topTrailing) {
                LiveWallpaperPreview(
                    item: ShaderCatalog.wallpaper(forID: "blackhole-gargantua"),
                    settings: WallpaperSettings(
                        selectedWallpaperID: "blackhole-gargantua",
                        isPlaying: true,
                        speed: 1.0,
                        brightness: 0.92,
                        saturation: 1.1,
                        targetFPS: 60,
                        renderScale: 1.0,
                        mouseReactive: true,
                        mouseReactivity: 1.2
                    ),
                    isPlaying: true
                )
                .frame(height: 155)
                .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.25), .black.opacity(0.88)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                Button {
                    controller.dismissPaywall()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.white.opacity(0.8))
                }
                .buttonStyle(.plain)
                .padding(14)

                VStack(alignment: .leading, spacing: 6) {
                    Spacer()
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(.yellow)
                        Text("LUMINAWALL PRO")
                            .font(.system(size: 11, weight: .heavy))
                            .tracking(1.4)
                            .foregroundStyle(.yellow)
                    }
                    Text("Unleash 240Hz Mouse-Reactive Metal")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Unlock \(controller.paywallHighlightedFeature.title) and every Pro capability on macOS.")
                        .font(.system(size: 12.5))
                        .foregroundStyle(.white.opacity(0.82))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }

            VStack(alignment: .leading, spacing: 16) {
                // Pro Features Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(ProFeature.allCases) { feature in
                        let isHighlighted = controller.paywallHighlightedFeature == feature
                        HStack(alignment: .top, spacing: 9) {
                            Image(systemName: feature.symbolName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(isHighlighted ? Color.yellow : Color.cyan)
                                .frame(width: 22, height: 22)
                                .background(
                                    (isHighlighted ? Color.yellow : Color.cyan).opacity(0.14),
                                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(feature.title)
                                    .font(.system(size: 11.5, weight: .semibold))
                                    .foregroundStyle(.primary)
                                Text(feature.subtitle)
                                    .font(.system(size: 10))
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            isHighlighted ? Color.yellow.opacity(0.08) : Color.primary.opacity(0.04),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(
                                    isHighlighted ? Color.yellow.opacity(0.55) : Color.primary.opacity(0.08),
                                    lineWidth: 1
                                )
                        )
                    }
                }

                // Plan Cards
                HStack(spacing: 12) {
                    ForEach(ProPlan.allCases) { plan in
                        let selected = controller.paywallSelectedPlan == plan
                        Button {
                            controller.paywallSelectedPlan = plan
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(plan.displayName)
                                        .font(.system(size: 13, weight: .bold))
                                    Spacer()
                                    if let badge = plan.badgeText {
                                        Text(badge)
                                            .font(.system(size: 9, weight: .heavy))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.yellow, in: Capsule())
                                            .foregroundStyle(.black)
                                    }
                                }
                                Text(plan.priceLabel)
                                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                                Text(plan.billingCadence)
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                selected ? Color.accentColor.opacity(0.16) : Color.primary.opacity(0.05),
                                in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .strokeBorder(
                                        selected ? Color.accentColor : Color.primary.opacity(0.12),
                                        lineWidth: selected ? 2 : 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Primary CTA Row
                HStack(spacing: 10) {
                    Button {
                        controller.purchaseSelectedPlan()
                    } label: {
                        Text("Upgrade · \(controller.paywallSelectedPlan.priceLabel)")
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    if controller.canStartFreeTrial {
                        Button {
                            controller.startFreeTrial()
                        } label: {
                            Text("Start 7-Day Free Trial")
                                .font(.system(size: 12.5, weight: .semibold))
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }

                Divider().opacity(0.25)

                // License Key Activation Row
                VStack(alignment: .leading, spacing: 6) {
                    Text("Already have a Pro license key?")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        TextField("LUMINA-PRO-XXXX-YYYY", text: $controller.licenseKeyInput)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12, design: .monospaced))
                        Button("Activate") {
                            controller.activateLicenseKey()
                        }
                        .buttonStyle(.bordered)
                        .disabled(controller.licenseKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    if let message = controller.licenseFeedbackMessage {
                        Text(message)
                            .font(.system(size: 11))
                            .foregroundStyle(controller.isLicenseFeedbackError ? Color.red : Color.green)
                    }
                }
            }
            .padding(20)
        }
        .frame(width: 600)
        .background(Color(nsColor: .windowBackgroundColor))
        .preferredColorScheme(.dark)
    }
}
