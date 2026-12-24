// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Aether",
    platforms: [.iOS(.v17)],
    targets: [
        .target(name: "AetherCore"),
        .testTarget(name: "AetherCoreTests", dependencies: ["AetherCore"])
    ]
)
