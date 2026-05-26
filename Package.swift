// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "CabinTogetherCabinValidator",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "CabinTogether", targets: ["CabinTogether"]),
        .executable(name: "CabinValidator", targets: ["CabinValidator"])
    ],
    targets: [
        .target(name: "CabinTogether"),
        .executableTarget(
            name: "CabinValidator",
            dependencies: ["CabinTogether"]
        ),
        .testTarget(
            name: "CabinTogetherTests",
            dependencies: ["CabinTogether"]
        )
    ],
    swiftLanguageModes: [.v6]
)
