// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "slot-map",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Slot Map", targets: ["Slot Map"])
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational"]
        ),
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Shared"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Slot Map",
            dependencies: [
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Pool", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),
        .testTarget(
            name: "Slot Map Tests",
            dependencies: [
                .target(name: "Slot Map"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Pool", package: "memory"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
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
