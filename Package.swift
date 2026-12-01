// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "snapshot",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Snapshot",
            targets: ["Snapshot"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        )
    ],
    targets: [
        .target(
            name: "Snapshot",
            dependencies: [
                .product(name: "Sequence", package: "sequence")
            ],
            path: "Sources/Snapshot"
        ),
        .testTarget(
            name: "Snapshot Tests",
            dependencies: [
                .target(name: "Snapshot")
            ],
            path: "Tests/Snapshot Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
