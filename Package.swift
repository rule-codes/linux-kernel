// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "linux-kernel",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Linux Kernel", targets: ["Linux Kernel"]),
        .library(name: "Linux Kernel Control Group", targets: ["Linux Kernel Control Group"]),
        .library(name: "Linux Kernel Loader", targets: ["Linux Kernel Loader"]),
        .library(name: "Linux Kernel Memory Shims", targets: ["Linux Kernel Memory Shims"]),
        .library(name: "Linux Kernel Memory Standard", targets: ["Linux Kernel Memory Standard"]),
        .library(name: "Linux Kernel Process", targets: ["Linux Kernel Process"]),
        .library(name: "Linux Kernel Thread", targets: ["Linux Kernel Thread"]),
    ],
    traits: [
        .trait(name: "Loader", description: "Dynamic library loader (dlopen/dlsym)")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/tis-elf", branch: "main"),
        .package(url: "https://github.com/rule-codes/dwarf", branch: "main"),
        .package(url: "https://github.com/rule-codes/linux-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/pair",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cpu",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/space",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/string",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main",
            traits: ["Map", "Shared", "Cursor", "Lock"]
        ),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: ["File", "Socket", "Environment", .trait(name: "Loader", condition: .when(traits: ["Loader"]))]
        ),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Linux Kernel",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .product(name: "String", package: "string"),
                .product(name: "Linux", package: "linux-publications"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Environment", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Thread", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Time", package: "iso-9945"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .product(name: "Binary", package: "binary"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Path", package: "path"),
                .product(name: "Space", package: "space"),
            ],
            swiftSettings: [.enableExperimentalFeature("LifetimeDependence")]
        ),
        .target(
            name: "Linux Kernel Loader",
            dependencies: [
                .product(name: "Linux", package: "linux-publications", condition: .when(traits: ["Loader"])),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945 Loader", package: "iso-9945", condition: .when(traits: ["Loader"])),
            ]
        ),
        .target(
            name: "Linux Kernel Process",
            dependencies: [
                .target(name: "Linux Kernel"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "String", package: "string"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "Path", package: "path"),
                .product(name: "Error", package: "error"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Linux Kernel Control Group",
            dependencies: [
                .target(name: "Linux Kernel Process"),
                .target(name: "Linux Kernel"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .target(
            name: "Linux Kernel Thread",
            dependencies: [
                .target(name: "Linux Kernel Process"),
                .target(name: "Linux Kernel"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
                .product(name: "Error", package: "error"),
            ]
        ),
        .executableTarget(
            name: "linux-thread-stack-fixture",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "Linux Kernel Thread"),
            ],
            path: "Tests/Fixture"
        ),
        .target(name: "Linux Kernel Shims"),
        .target(
            name: "Linux Kernel Reference Shims",
            dependencies: [.target(name: "Linux Kernel Shims")]
        ),
        .target(
            name: "Linux Kernel Memory Standard",
            dependencies: [
                .target(name: "Linux Kernel"),
                .target(name: "Linux Kernel Memory Shims", condition: .when(platforms: [.linux])),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .product(name: "Path", package: "path"),
                .product(name: "String", package: "string"),
                .product(name: "TIS ELF", package: "tis-elf"),
                .product(name: "DWARF", package: "dwarf"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Linux Kernel Memory Shims",
            linkerSettings: [.linkedLibrary("dl", .when(platforms: [.linux]))]
        ),
        .testTarget(
            name: "Linux Kernel Memory Standard Tests",
            dependencies: [
                .target(name: "Linux Kernel Memory Standard"),
                .target(name: "Linux Kernel"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Path", package: "path"),
                .product(name: "DWARF", package: "dwarf"),
                .product(name: "TIS ELF", package: "tis-elf"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Linux Kernel Control Group Tests",
            dependencies: [
                .target(name: "Linux Kernel Control Group"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .testTarget(
            name: "Linux Kernel Loader Tests",
            dependencies: [
                .target(name: "Linux Kernel"),
                .target(name: "Linux Kernel Loader"),
                .product(name: "Linux", package: "linux-publications", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945 Loader", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "String", package: "string", condition: .when(traits: ["Loader"])),
            ]
        ),
        .testTarget(
            name: "Linux Kernel Process Tests",
            dependencies: [
                .target(name: "Linux Kernel Process"),
                .target(name: "Linux Kernel"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "Path", package: "path"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Linux Kernel Thread Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "linux-thread-stack-fixture"),
                .target(name: "Linux Kernel Thread"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .testTarget(
            name: "Linux Kernel Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "Linux Kernel"),
                .target(name: "Linux Kernel Reference Shims", condition: .when(platforms: [.linux])),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Error", package: "error"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Path", package: "path"),
                .product(name: "Memory", package: "memory"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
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
