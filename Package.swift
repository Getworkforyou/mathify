// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Mathify",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "mathify",
            targets: ["Mathify"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.0"),
        .package(url: "https://github.com/drmohundro/SWXMLHash.git", from: "7.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "Mathify",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "SWXMLHash", package: "SWXMLHash"),
            ],
            path: "Sources/Mathify"
        ),
        .testTarget(
            name: "MathifyTests",
            dependencies: ["Mathify"],
            path: "Tests/MathifyTests"
        )
    ]
)
