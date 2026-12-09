// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LuminaWall",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "LuminaWallCore",
            targets: ["LuminaWallCore"]
        ),
        .executable(
            name: "LuminaWall",
            targets: ["LuminaWall"]
        )
    ],
    targets: [
        .target(
            name: "LuminaWallCore",
            path: "Sources/LuminaWallCore",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("Metal"),
                .linkedFramework("MetalKit"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("IOKit"),
                .linkedFramework("QuartzCore")
            ]
        ),
        .executableTarget(
            name: "LuminaWall",
            dependencies: ["LuminaWallCore"],
            path: "Sources/LuminaWall",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("UniformTypeIdentifiers")
            ]
        ),
        .testTarget(
            name: "LuminaWallCoreTests",
            dependencies: ["LuminaWallCore"],
            path: "Tests/LuminaWallCoreTests"
        )
    ]
)
