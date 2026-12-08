// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KeepAwakePackage",
    products: [
        .library(name: "KeepAwakeCore", targets: ["KeepAwakeCore"]),
    ],
    targets: [
        .target(
            name: "KeepAwakeCore",
            path: "Sources/KeepAwakeCore"
        ),
        .testTarget(
            name: "KeepAwakeCoreTests",
            dependencies: ["KeepAwakeCore"],
            path: "Tests/KeepAwakeCoreTests"
        ),
    ]
)
