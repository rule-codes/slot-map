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

        .library(name: "SlotMap Primitive", targets: ["SlotMap Primitive"]),

        .library(name: "SlotMap", targets: ["SlotMap"]),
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
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main"
        ),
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
            name: "SlotMap Primitive",
            dependencies: [
                .product(name: "Store", package: "store"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Index", package: "index"),
                .product(name: "Storage", package: "storage"),
            ]
        ),

        .target(
            name: "SlotMap",
            dependencies: [
                .target(name: "SlotMap Primitive"),
                .product(name: "Store", package: "store"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Storage", package: "storage"),
            ]
        ),

        .testTarget(
            name: "SlotMap Tests",
            dependencies: [
                .target(name: "SlotMap"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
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
