// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WebApiClient",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "WebApiClientShared",
            targets: ["WebApiClientShared"]
        ),
        .library(
            name: "InvoiceSummaryWidgets",
            targets: ["InvoiceSummaryWidgets"]
        )
    ],
    targets: [
        .target(
            name: "WebApiClientShared",
            path: "Sources/WebApiClientShared"
        ),
        .target(
            name: "InvoiceSummaryWidgets",
            dependencies: [
                "WebApiClientShared"
            ],
            path: "Sources/InvoiceSummaryWidgets"
        ),
        .testTarget(
            name: "WebApiClientSharedTests",
            dependencies: ["WebApiClientShared"],
            path: "Tests/WebApiClientSharedTests"
        )
    ]
)
