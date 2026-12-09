import LuminaWallCore
import SwiftUI

struct GalleryWindowView: View {
    @Bindable var controller: WallpaperController

    private let gridColumns = [
        GridItem(.adaptive(minimum: 215, maximum: 280), spacing: 14)
    ]

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                headerBar
                Divider().opacity(0.25)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        heroPreviewCard
                        categoryBar
                        wallpaperGrid
                    }
                    .padding(20)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider().opacity(0.3)

            InspectorPanelView(controller: controller)
        }
        .frame(minWidth: 940, minHeight: 640)
        .background(Color(nsColor: .windowBackgroundColor))
        .preferredColorScheme(.dark)
        .sheet(isPresented: $controller.isPaywallPresented) {
            ProPaywallSheet(controller: controller)
        }
    }

    private var headerBar: some View {
        HStack(spacing: 14) {
            HStack(spacing: 9) {
                Image(systemName: "sparkles.tv.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.cyan, .purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                VStack(alignment: .leading, spacing: 1) {
                    Text("LuminaWall")
                        .font(.system(size: 16, weight: .bold))
                    Text("\(controller.stockWallpapers.count) GPU-Powered Stock Wallpapers")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .font(.system(size: 12))
                TextField("Search wallpapers…", text: $controller.searchQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .frame(width: 170)
                if !controller.searchQuery.isEmpty {
                    Button {
                        controller.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            Button {
                controller.presentPaywall(for: .proWallpapers)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: controller.isProUnlocked ? "crown.fill" : "crown")
                        .font(.system(size: 11, weight: .bold))
                    Text(controller.isProUnlocked ? controller.proStatus.badgeLabel : "Upgrade to Pro")
                        .font(.system(size: 11.5, weight: .bold))
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(
                    controller.isProUnlocked
                        ? AnyShapeStyle(Color.yellow.opacity(0.18))
                        : AnyShapeStyle(
                            LinearGradient(
                                colors: [Color(red: 1.0, green: 0.80, blue: 0.25), Color(red: 1.0, green: 0.52, blue: 0.14)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        ),
                    in: Capsule()
                )
                .foregroundStyle(controller.isProUnlocked ? Color.yellow : Color.black)
            }
            .buttonStyle(.plain)

            Button {
                controller.selectRandomWallpaper()
            } label: {
                Label("Shuffle", systemImage: "shuffle")
            }
            .buttonStyle(.bordered)
            .controlSize(.regular)

            Button {
                controller.togglePlayback()
            } label: {
                Label(
                    controller.settings.isPlaying ? "Pause" : "Play",
                    systemImage: controller.settings.isPlaying ? "pause.fill" : "play.fill"
                )
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.regular)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 13)
        .background(.ultraThinMaterial)
    }

    private var heroPreviewCard: some View {
        let heroItem = controller.heroWallpaper
        let previewingPro = controller.isPreviewingLockedPro

        return ZStack(alignment: .bottomLeading) {
            LiveWallpaperPreview(
                item: heroItem,
                settings: controller.heroPreviewSettings,
                isPlaying: controller.settings.isPlaying
            )
            .frame(height: 235)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            LinearGradient(
                colors: [.clear, .black.opacity(0.76)],
                startPoint: .center,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .allowsHitTesting(false)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        if previewingPro {
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                Text("PRO LIVE PREVIEW")
                            }
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(0.8)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(Color.yellow, in: Capsule())
                            .foregroundStyle(.black)
                        } else {
                            Text(controller.settings.isDesktopActive ? "LIVE ON DESKTOP" : "PREVIEW ONLY")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.8)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(
                                    controller.settings.isDesktopActive
                                        ? Color.green.opacity(0.85)
                                        : Color.orange.opacity(0.85),
                                    in: Capsule()
                                )
                                .foregroundStyle(.black)
                        }

                        Label(
                            heroItem.category.rawValue,
                            systemImage: heroItem.category.symbolName
                        )
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.88))
                    }

                    Text(heroItem.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)

                    Text(previewingPro ? "Move your mouse across the preview to test Pro physics — unlock to apply to your desktop." : heroItem.subtitle)
                        .font(.system(size: 12.5))
                        .foregroundStyle(.white.opacity(0.84))
                }

                Spacer()

                if previewingPro {
                    HStack(spacing: 8) {
                        Button("Back") {
                            controller.exitProPreview()
                        }
                        .buttonStyle(.bordered)

                        Button {
                            controller.presentPaywall(for: .proWallpapers)
                        } label: {
                            Label("Unlock & Apply", systemImage: "crown.fill")
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    LinearGradient(
                                        colors: [Color(red: 1.0, green: 0.82, blue: 0.28), Color(red: 1.0, green: 0.54, blue: 0.14)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    in: Capsule()
                                )
                                .foregroundStyle(.black)
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    HStack(spacing: 8) {
                        Button {
                            controller.selectAdjacentWallpaper(offset: -1)
                        } label: {
                            Image(systemName: "chevron.left")
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(.bordered)
                        .help("Previous wallpaper")

                        Button {
                            controller.selectAdjacentWallpaper(offset: 1)
                        } label: {
                            Image(systemName: "chevron.right")
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(.bordered)
                        .help("Next wallpaper")
                    }
                }
            }
            .padding(18)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(previewingPro ? Color.yellow.opacity(0.65) : Color.white.opacity(0.14), lineWidth: previewingPro ? 1.8 : 1)
        )
        .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
    }

    private var categoryBar: some View {
        HStack(spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryPill(
                        title: "All",
                        count: controller.count(for: nil),
                        icon: "square.grid.2x2.fill",
                        category: nil
                    )
                    ForEach(WallpaperCategory.allCases) { category in
                        categoryPill(
                            title: category.rawValue,
                            count: controller.count(for: category),
                            icon: category.symbolName,
                            category: category
                        )
                    }
                }
            }

            // Tier filter (All / Free / Pro)
            Picker("Tier", selection: $controller.tierFilter) {
                Text("All").tag(WallpaperTierFilter.all)
                Text("Free (\(controller.freeWallpaperCount))").tag(WallpaperTierFilter.free)
                Text("Pro (\(controller.proWallpaperCount))").tag(WallpaperTierFilter.pro)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 195)
        }
    }

    @ViewBuilder
    private func categoryPill(title: String, count: Int, icon: String, category: WallpaperCategory?) -> some View {
        let isSelected = controller.selectedCategory == category
        Button {
            controller.selectedCategory = category
        } label: {
            HStack(spacing: 6) {
                Label(title, systemImage: icon)
                    .font(.system(size: 12, weight: .medium))
                Text("\(count)")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 1.5)
                    .background(
                        isSelected ? Color.white.opacity(0.22) : Color.primary.opacity(0.10),
                        in: Capsule()
                    )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                isSelected ? Color.accentColor : Color.primary.opacity(0.08),
                in: Capsule()
            )
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var wallpaperGrid: some View {
        if controller.filteredWallpapers.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 32))
                    .foregroundStyle(.secondary)
                Text("No matching wallpapers")
                    .font(.headline)
                Button("Clear Filter") {
                    controller.selectedCategory = nil
                    controller.tierFilter = .all
                    controller.searchQuery = ""
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 48)
        } else {
            LazyVGrid(columns: gridColumns, spacing: 14) {
                ForEach(controller.filteredWallpapers) { item in
                    WallpaperCardView(
                        item: item,
                        thumbnail: controller.thumbnails[item.id],
                        isSelected: controller.activeWallpaper.id == item.id,
                        isPreviewing: controller.previewingProWallpaper?.id == item.id,
                        isHovered: controller.hoveredWallpaperID == item.id,
                        isLocked: controller.isLocked(item),
                        onAppearCard: {
                            controller.ensureThumbnail(for: item)
                        },
                        onHoverChange: { hovering in
                            if hovering {
                                controller.hoveredWallpaperID = item.id
                            } else if controller.hoveredWallpaperID == item.id {
                                controller.hoveredWallpaperID = nil
                            }
                        }
                    ) {
                        controller.selectWallpaper(item)
                    }
                }
            }
        }
    }
}
