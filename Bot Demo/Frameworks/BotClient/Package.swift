// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "BotClient",
    defaultLocalization: "en",
    // Supported localizations: en, ja — see Sources/BotClient/Resources/Localizable.xcstrings
    platforms: [
        .iOS(.v18)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "BotClient",
            targets: ["BotClient"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "BotClient",
            resources: [
                .copy("Resources/BotClientWebResources"),
                .process("Resources/Localizable.xcstrings"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
