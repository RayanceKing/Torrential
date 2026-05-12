// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TorrentialUI",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(
            name: "TorrentialUI",
            targets: ["TorrentialUI"]
        ),
    ],
    dependencies: [
        .package(path: "../TorrentialCore"),
    ],
    targets: [
        .target(
            name: "TorrentialUI",
            dependencies: ["TorrentialCore"]
        ),
    ]
)
