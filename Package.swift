// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FichaCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FichaCore",
            targets: ["FichaCore"]
        )
    ],
    targets: [
        .target(
            name: "FichaCore",
            path: "Sources/FichaCore"
        ),
        .testTarget(
            name: "FichaCoreTests",
            dependencies: ["FichaCore"],
            path: "Tests/FichaCoreTests"
        )
    ]
)
