// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DebtFlow",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "DebtFlow", targets: ["DebtFlow"])
    ],
    targets: [
        .target(
            name: "DebtFlow",
            path: ".",
            exclude: [
                "AGENTS.md",
                "README.md",
                "Harness",
                "Resources",
                "Tests",
                "ViewModels",
                "Views"
            ],
            sources: ["Models", "Services", "Persistence"]
        ),
        .testTarget(
            name: "DebtFlowTests",
            dependencies: ["DebtFlow"],
            path: "Tests"
        )
    ]
)
