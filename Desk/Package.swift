// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Desk",
    platforms: [.iOS("26.0")],
    products: [
        .library(name: "DeskUI", targets: ["DeskUI"]),
    ],
    targets: [
        .target(name: "DeskCore"),
        .target(name: "DeskUI", dependencies: ["DeskCore"]),
        .testTarget(name: "DeskCoreTests", dependencies: ["DeskCore"]),
    ]
)
