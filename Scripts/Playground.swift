// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Aether",
    platforms: [.iOS("17.0")],
    products: [
        .iOSApplication(
            name: "Aether",
            targets: ["AppModule"],
            displayVersion: "0.1",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .earth),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [.pad],
            supportedInterfaceOrientations: [
                .portrait, .portraitUpsideDown, .landscapeLeft, .landscapeRight
            ]
        )
    ],
    targets: [.executableTarget(name: "AppModule", path: ".")]
)
