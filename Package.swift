// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FormaCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FormaCore",
            targets: ["FormaCore"]
        )
    ],
    targets: [
        .target(
            name: "FormaCore",
            path: "Sources/FormaCore"
        ),
        .testTarget(
            name: "FormaCoreTests",
            dependencies: ["FormaCore"],
            path: "Tests/FormaCoreTests"
        )
    ]
)
