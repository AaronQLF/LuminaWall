import AppKit
import LuminaWallCore
import SwiftUI

struct WallpaperCardView: View {
    let item: WallpaperItem
    let thumbnail: NSImage?
    let isSelected: Bool
    let isPreviewing: Bool
    let isHovered: Bool
    let isLocked: Bool
    let onAppearCard: () -> Void
    let onHoverChange: (Bool) -> Void
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topLeading) {
                    thumbnailPreview
                        .frame(height: 124)
                        .clipped()

                    // Subtle bottom gradient for crisp overlay legibility
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.55)],
                        startPoint: .center,
                        endPoint: .bottom
                    )

                    HStack {
                        Label(item.category.rawValue, systemImage: item.category.symbolName)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.black.opacity(0.45), in: Capsule())

                        Spacer()

                        if isSelected {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Active")
                            }
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.accentColor, in: Capsule())
                        } else if isPreviewing {
                            HStack(spacing: 4) {
                                Image(systemName: "eye.fill")
                                Text("Previewing")
                            }
                            .font(.system(size: 9.5, weight: .heavy))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.yellow, in: Capsule())
                        } else if isLocked {
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                Text("PRO")
                            }
                            .font(.system(size: 9.5, weight: .heavy))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.84, blue: 0.32), Color(red: 1.0, green: 0.62, blue: 0.16)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: Capsule()
                            )
                        } else {
                            Text("FREE")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white.opacity(0.9))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3.5)
                                .background(Color.green.opacity(0.32), in: Capsule())
                                .overlay(Capsule().strokeBorder(Color.green.opacity(0.55), lineWidth: 0.8))
                        }
                    }
                    .padding(8)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(item.name)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        Spacer()

                        if item.videoURL != nil {
                            Image(systemName: "film.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(item.subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.55))
            }
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(
                        isSelected
                            ? Color.accentColor
                            : (isPreviewing ? Color.yellow : (isHovered ? Color.white.opacity(0.35) : Color.white.opacity(0.10))),
                        lineWidth: (isSelected || isPreviewing) ? 2.2 : 1.0
                    )
            )
            .shadow(
                color: isSelected
                    ? Color.accentColor.opacity(0.30)
                    : Color.black.opacity(isHovered ? 0.35 : 0.18),
                radius: isSelected ? 12 : (isHovered ? 10 : 5),
                y: isHovered ? 4 : 2
            )
            .scaleEffect(isHovered ? 1.015 : 1.0)
            .animation(.easeOut(duration: 0.16), value: isHovered)
            .animation(.easeOut(duration: 0.16), value: isSelected)
        }
        .buttonStyle(.plain)
        .onAppear {
            onAppearCard()
        }
        .onHover { hovering in
            onHoverChange(hovering)
        }
    }

    @ViewBuilder
    private var thumbnailPreview: some View {
        if let thumbnail {
            Image(nsImage: thumbnail)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            LinearGradient(
                colors: [
                    Color(red: item.palette.primary.r, green: item.palette.primary.g, blue: item.palette.primary.b),
                    Color(red: item.palette.secondary.r, green: item.palette.secondary.g, blue: item.palette.secondary.b),
                    Color(red: item.palette.tertiary.r, green: item.palette.tertiary.g, blue: item.palette.tertiary.b)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay {
                if item.videoURL != nil {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
    }
}
