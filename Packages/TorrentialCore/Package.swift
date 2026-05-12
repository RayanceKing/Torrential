// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TorrentialCore",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(
            name: "TorrentialCore",
            targets: ["TorrentialCore"]
        ),
    ],
    targets: [
        .target(
            name: "TorrentialCore"
        ),
        .testTarget(
            name: "TorrentialCoreTests",
            dependencies: ["TorrentialCore"]
        ),
    ]
)
