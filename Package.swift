// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iso-8825-1",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ISO 8825-1", targets: ["ISO 8825-1"]),
        .library(name: "ISO 8825-1 Test Support", targets: ["ISO 8825-1 Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8824-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "ISO 8825-1",
            dependencies: [
                .product(name: "ISO", package: "iso-publications"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "ISO 8825", package: "iso-8825"),
            ]
        ),
        .target(
            name: "ISO 8825-1 Test Support",
            dependencies: [
                .target(name: "ISO 8825-1"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "ISO 8825-1 Tests",
            dependencies: [
                .target(name: "ISO 8825-1"),
                .target(name: "ISO 8825-1 Test Support"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "Random", package: "random"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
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
