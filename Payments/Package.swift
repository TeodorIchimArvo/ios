// swift-tools-version: 5.9
//
//  Payments
//
//  Tap Payments tokenization split into a domain core and an infrastructure
//  layer. Consumers (the Arvo app) depend on PaymentsDomain for entity / port /
//  use-case types and on PaymentsInfrastructure at the composition root only.
//

import PackageDescription

let package = Package(
    name: "Payments",
    platforms: [
        .iOS(.v17),
        .macOS(.v10_15)
    ],
    products: [
        .library(name: "PaymentsDomain", targets: ["PaymentsDomain"]),
        .library(name: "PaymentsInfrastructure", targets: ["PaymentsInfrastructure"]),
    ],
    dependencies: [
        .package(path: "../Common"),
        .package(path: "../Networking"),
        .package(url: "https://github.com/Tap-Payments/Card-iOS.git", from: "1.0.6"),
    ],
    targets: [
        .target(
            name: "PaymentsDomain",
            dependencies: [
                .product(name: "CommonDomain", package: "Common"),
            ]
        ),
        .target(
            name: "PaymentsInfrastructure",
            dependencies: [
                "PaymentsDomain",
                .product(name: "CommonDomain", package: "Common"),
                .product(name: "CommonDTO", package: "Common"),
                .product(name: "CommonLogging", package: "Common"),
                .product(name: "Networking", package: "Networking"),
                .product(name: "Card-iOS", package: "Card-iOS"),
            ]
        ),
        .testTarget(
            name: "PaymentsDomainTests",
            dependencies: [
                "PaymentsDomain",
                .product(name: "CommonDomain", package: "Common"),
            ]
        ),
        .testTarget(
            name: "PaymentsInfrastructureTests",
            dependencies: [
                "PaymentsInfrastructure",
                .product(name: "CommonDomain", package: "Common"),
                .product(name: "CommonDTO", package: "Common"),
                .product(name: "Networking", package: "Networking"),
            ]
        ),
    ]
)
