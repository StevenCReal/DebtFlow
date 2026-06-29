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
                "AppTarget",
                "DebtFlow.xcodeproj",
                "Harness",
                "project.yml",
                "Resources",
                "Tests",
                "UITests",
            ],
            sources: ["App", "Models", "Services", "Persistence", "ViewModels", "Views"],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "DebtFlowTests",
            dependencies: ["DebtFlow"],
            path: "Tests"
        )
    ]
)
