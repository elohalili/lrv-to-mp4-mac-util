// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "LRVToMP4MacUtil",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "LRVToMP4Core",
            targets: ["LRVToMP4Core"]
        ),
        .executable(
            name: "LRVToMP4MacUtil",
            targets: ["LRVToMP4MacUtil"]
        ),
        .executable(
            name: "lrv-to-mp4-cli",
            targets: ["LRVToMP4CLI"]
        ),
    ],
    targets: [
        .target(
            name: "LRVToMP4Core"
        ),
        .executableTarget(
            name: "LRVToMP4MacUtil",
            dependencies: ["LRVToMP4Core"]
        ),
        .executableTarget(
            name: "LRVToMP4CLI",
            dependencies: ["LRVToMP4Core"]
        ),
        .testTarget(
            name: "LRVToMP4MacUtilTests",
            dependencies: ["LRVToMP4Core"]
        ),
    ]
)
