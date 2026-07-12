// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SheetFlow",
    platforms: [
        .iOS(.v15),
        .macCatalyst(.v15)
    ],
    products: [
        .library(
            name: "SheetFlow",
            targets: ["SheetFlow"]
        )
    ],
    targets: [
        .target(
            name: "SheetFlow",
            path: "Sources/SheetFlow"
        ),
        .testTarget(
            name: "SheetFlowTests",
            dependencies: ["SheetFlow"],
            path: "Tests/SheetFlowTests"
        )
    ]
)
