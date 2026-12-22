// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "conformance",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Conformance", targets: ["Conformance"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Conformance",
            dependencies: [],
            path: "Sources/Conformance"
        ),
        .testTarget(
            name: "Conformance Tests",
            dependencies: [
                .target(name: "Conformance")
            ],
            path: "Tests/Conformance Tests"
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
