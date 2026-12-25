// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "syzygy-ui-ios",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "syzygy-ui-ios",
            targets: ["syzygy-ui-ios"]
        ),
    ],
    targets: [
        .target(
            name: "syzygy-ui-ios"
        ),
        .testTarget(
            name: "syzygy-ui-iosTests",
            dependencies: ["syzygy-ui-ios"],
            exclude: ["Snapshots"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
