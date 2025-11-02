// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PhotoCleaner",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "PhotoCleaner",
            targets: ["PhotoCleaner"]
        )
    ],
    targets: [
        .target(
            name: "PhotoCleaner",
            path: "Sources/PhotoCleaner"
        ),
        .testTarget(
            name: "PhotoCleanerTests",
            dependencies: ["PhotoCleaner"],
            path: "Tests/PhotoCleanerTests"
        )
    ]
)
