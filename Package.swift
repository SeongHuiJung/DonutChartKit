// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DonutChartKit",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "DonutChartKit",
            targets: ["DonutChartKit"]),
    ],
    targets: [
        .target(
            name: "DonutChartKit"),
        .testTarget(
            name: "DonutChartKitTests",
            dependencies: ["DonutChartKit"]),
    ]
)
