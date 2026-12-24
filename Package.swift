// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Aether",
    platforms: [.iOS(.v17)],
    products: [.library(name: "Aether", targets: ["Aether"])],
    targets: [
        .target(name: "Aether", dependencies: ["AetherCore"]),
        .target(name: "AetherCore"),
        .testTarget(name: "AetherCoreTests", dependencies: ["AetherCore"])
    ]
)
