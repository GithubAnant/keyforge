// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Keyforge",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Keyforge", targets: ["Keyforge"])
    ],
    targets: [
        .target(name: "KeyforgeCore"),
        .executableTarget(
            name: "Keyforge",
            dependencies: ["KeyforgeCore"]
        ),
        .testTarget(
            name: "KeyforgeCoreTests",
            dependencies: ["KeyforgeCore"]
        )
    ]
)
