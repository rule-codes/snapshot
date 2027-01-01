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
        ),
        .package(
            url: "https://github.com/rule-codes/difference",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Snapshot",
            dependencies: [
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Difference", package: "difference"),
            ],
            path: "Sources/Snapshot"
        ),
        .testTarget(
            name: "Snapshot Tests",
            dependencies: [
                .target(name: "Snapshot"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
