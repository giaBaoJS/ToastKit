// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ToastKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "ToastKit",
            targets: ["ToastKit"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-docc-plugin", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "ToastKit",
            path: "Sources/ToastKit",
            swiftSettings: [
                .enableUpcomingFeature("IsolatedDefaultValues"),
            ]
        ),
        .testTarget(
            name: "ToastKitTests",
            dependencies: ["ToastKit"],
            path: "Tests/ToastKitTests",
            swiftSettings: [
                .enableUpcomingFeature("IsolatedDefaultValues"),
            ]
        ),
    ]
)
