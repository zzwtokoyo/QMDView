// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "QMDView",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/johnsundell/ink.git", from: "0.6.0"),
    ],
    targets: [
        .executableTarget(
            name: "QMDView",
            dependencies: [
                .product(name: "Ink", package: "ink"),
            ],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency"),
            ]
        ),
    ]
)
