// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "linux-standard",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [

        .library(name: "Linux Kernel File Standard", targets: ["Linux Kernel File Standard"]),
        .library(name: "Linux Kernel Pipe Standard", targets: ["Linux Kernel Pipe Standard"]),
        .library(name: "Linux Kernel Socket Standard", targets: ["Linux Kernel Socket Standard"]),
        .library(name: "Linux Kernel Memory Standard", targets: ["Linux Kernel Memory Standard"]),
        .library(
            name: "Linux Kernel Descriptor Standard",
            targets: ["Linux Kernel Descriptor Standard"]
        ),
        .library(name: "Linux Kernel Futex Standard", targets: ["Linux Kernel Futex Standard"]),
        .library(name: "Linux Kernel System Standard", targets: ["Linux Kernel System Standard"]),
        .library(name: "Linux Kernel Event Standard", targets: ["Linux Kernel Event Standard"]),
        .library(name: "Linux Kernel Process Standard", targets: ["Linux Kernel Process Standard"]),
        .library(name: "Linux Kernel Timer Standard", targets: ["Linux Kernel Timer Standard"]),
        .library(name: "Linux Kernel Signal Standard", targets: ["Linux Kernel Signal Standard"]),
        .library(name: "Linux Kernel IO Standard", targets: ["Linux Kernel IO Standard"]),
        .library(
            name: "Linux Kernel IO Uring Standard",
            targets: ["Linux Kernel IO Uring Standard"]
        ),

        .library(name: "Linux Loader Standard", targets: ["Linux Loader Standard"]),
        .library(name: "Linux Memory Standard", targets: ["Linux Memory Standard"]),
    ],
    traits: [
        .trait(name: "Loader", description: "Dynamic library loader (dlopen/dlsym)")
    ],
    dependencies: [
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
            url: "https://github.com/rule-codes/loader-vocabulary",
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
            url: "https://github.com/rule-codes/random",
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
            traits: [.trait(name: "Loader", condition: .when(traits: ["Loader"]))]
        ),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main", traits: ["Tagged"]),
    ],
    targets: [

        .target(
            name: "Linux Standard Core",
            dependencies: [
                .product(name: "ISO 9945 Core", package: "iso-9945")
            ]
        ),

        .target(
            name: "Linux Kernel Shims",
            dependencies: []
        ),
        .target(
            name: "Linux Kernel Reference Shims",
            dependencies: [
                .target(name: "Linux Kernel Shims")
            ]
        ),
        .target(
            name: "Linux Memory Shims",
            dependencies: [],
            linkerSettings: [
                .linkedLibrary("dl", .when(platforms: [.linux]))
            ]
        ),

        .target(
            name: "Linux Kernel File Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Linux Kernel Pipe Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Random", package: "random"),
                .product(name: "Path", package: "path"),
                .product(name: "Pair", package: "pair"),
            ]
        ),

        .target(
            name: "Linux Kernel Socket Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Linux Kernel Memory Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .product(name: "Memory", package: "memory"),
                .product(name: "ISO 9945 Kernel Memory", package: "iso-9945"),
                .product(name: "Error", package: "error"),
                .product(name: "Random", package: "random"),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "Linux Kernel Descriptor Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Random", package: "random"),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "Linux Kernel Futex Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Random", package: "random"),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "Linux Kernel System Standard",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "CPU", package: "cpu"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Thread", package: "iso-9945"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Path", package: "path"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),

        .target(
            name: "Linux Kernel Event Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945 Kernel Time", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Linux Kernel Process Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Linux Kernel Timer Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
            ]
        ),

        .target(
            name: "Linux Kernel Signal Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
            ]
        ),

        .target(
            name: "Linux Kernel IO Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel File Standard"),
                .target(name: "Linux Kernel Descriptor Standard"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
            ]
        ),

        .target(
            name: "Linux Kernel IO Uring Standard",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Linux Kernel IO Standard"),
                .target(name: "Linux Kernel Event Standard"),
                .target(name: "Linux Kernel File Standard"),
                .target(name: "Linux Kernel Pipe Standard"),
                .target(name: "Linux Kernel Futex Standard"),
                .target(name: "Linux Kernel Socket Standard"),
                .target(name: "Linux Kernel System Standard"),
                .target(name: "Linux Kernel Memory Standard"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
                .product(name: "Space", package: "space"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Core", package: "iso-9945", condition: .when(platforms: [.linux])),
                .product(name: "Difference", package: "difference", condition: .when(platforms: [.linux])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(platforms: [.linux])),
            ],
            swiftSettings: [.enableExperimentalFeature("LifetimeDependence")]
        ),

        .target(
            name: "Linux Loader Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Kernel Shims", condition: .when(platforms: [.linux])),
                .product(name: "Loader Vocabulary", package: "loader-vocabulary", condition: .when(traits: ["Loader"])),
                .product(name: "String", package: "string", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945 Core", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945 Loader", package: "iso-9945", condition: .when(traits: ["Loader"])),
            ]
        ),

        .target(
            name: "Linux Memory Standard",
            dependencies: [
                .target(name: "Linux Standard Core"),
                .target(name: "Linux Memory Shims", condition: .when(platforms: [.linux])),
            ]
        ),

        .testTarget(
            name: "Linux Kernel Standard Tests",
            dependencies: [
                .target(name: "Linux Kernel File Standard"),
                .target(name: "Linux Kernel Pipe Standard"),
                .target(name: "Linux Kernel Socket Standard"),
                .target(name: "Linux Kernel Memory Standard"),
                .target(name: "Linux Kernel Descriptor Standard"),
                .target(name: "Linux Kernel Futex Standard"),
                .target(name: "Linux Kernel System Standard"),
                .target(name: "Linux Kernel Event Standard"),
                .target(name: "Linux Kernel Process Standard"),
                .target(name: "Linux Kernel Timer Standard"),
                .target(name: "Linux Kernel Signal Standard"),
                .target(name: "Linux Kernel IO Uring Standard"),
                .target(name: "Linux Kernel Reference Shims", condition: .when(platforms: [.linux])),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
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
