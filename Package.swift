// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "NewIcon",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "NewIconCore", targets: ["NewIconCore"]),
        .executable(name: "new-icon-cli", targets: ["NewIconCLI"]),
        .executable(name: "new-icon-daemon", targets: ["NewIconDaemon"]),
        .executable(name: "NewIconApp", targets: ["NewIconApp"])
    ],
    targets: [
        .target(
            name: "NewIconCore",
            resources: [
                .copy("Resources")
            ],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("CoreServices"),
                .linkedFramework("ImageIO")
            ]
        ),
        .executableTarget(
            name: "NewIconCLI",
            dependencies: ["NewIconCore"]
        ),
        .executableTarget(
            name: "NewIconDaemon",
            dependencies: ["NewIconCore"]
        ),
        .executableTarget(
            name: "NewIconApp",
            dependencies: ["NewIconCore"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI")
            ]
        ),
        .testTarget(
            name: "NewIconCoreTests",
            dependencies: ["NewIconCore"]
        )
    ]
)
