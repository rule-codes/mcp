// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "mcp",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "MCP",
            targets: ["MCP"]
        ),
        .library(
            name: "MCP Server HTTP",
            targets: ["MCP Server HTTP"]
        ),
        .library(
            name: "MCP Interface",
            targets: ["MCP Interface"]
        ),
    ],
    traits: [
        .trait(
            name: "HTTP",
            description: "MCP Server HTTP: the server over Streamable HTTP, with RFC 9110 requests and responses."
        ),
        .trait(
            name: "Interface",
            description: "MCP Interface: the tools of a server from an interface of interface and an implementation of it"
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros", "Operation"]),
        .package(
            url: "https://github.com/rule-codes/jsonrpc-org-json-rpc",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/linux-foundation-model-context-protocol",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6454", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/operation", branch: "main"),
    ],
    targets: [
        .target(
            name: "MCP",
            dependencies: [
                .product(name: "JSON", package: "json"),
                .product(name: "JSON RPC", package: "jsonrpc-org-json-rpc"),
                .product(name: "Linux Foundation Model Context Protocol", package: "linux-foundation-model-context-protocol"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
            ]
        ),
        .target(
            name: "MCP Server HTTP",
            dependencies: [
                .target(name: "MCP"),
                .product(name: "Byte", package: "byte"),
                .product(name: "JSON RPC", package: "jsonrpc-org-json-rpc"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 6454", package: "ietf-rfc-6454"),
            ]
        ),
        .target(
            name: "MCP Interface",
            dependencies: [
                .target(name: "MCP"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Operation", package: "json"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Operation", package: "operation"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
            ]
        ),
        .testTarget(
            name: "MCP Tests",
            dependencies: [
                .target(name: "MCP"),
                .product(name: "JSON", package: "json"),
            ]
        ),
        .testTarget(
            name: "MCP Interface Tests",
            dependencies: [
                .target(name: "MCP"),
                .target(name: "MCP Interface"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Interface", package: "interface"),
            ]
        ),
        .testTarget(
            name: "MCP Server HTTP Tests",
            dependencies: [
                .target(name: "MCP"),
                .target(name: "MCP Server HTTP"),
                .product(name: "Byte", package: "byte"),
                .product(name: "JSON", package: "json"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6454", package: "ietf-rfc-6454"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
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
