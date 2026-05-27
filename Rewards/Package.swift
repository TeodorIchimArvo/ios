// swift-tools-version: 5.9
//
//  Rewards
//
//  Loyalty / referral / milestone surface split into a domain core and an
//  infrastructure layer, mirroring the Payments package shape. Consumers
//  (the Arvo app) depend on RewardsDomain for entity / port / use-case
//  types and on RewardsInfrastructure at the composition root only.
//

import PackageDescription

let package = Package(
    name: "Rewards",
    platforms: [
        .iOS(.v17),
        .macOS(.v10_15)
    ],
    products: [
        .library(name: "RewardsDomain", targets: ["RewardsDomain"]),
        .library(name: "RewardsInfrastructure", targets: ["RewardsInfrastructure"]),
    ],
    dependencies: [
        .package(path: "../Common"),
        .package(path: "../Networking"),
    ],
    targets: [
        .target(
            name: "RewardsDomain",
            dependencies: [
                .product(name: "CommonDomain", package: "Common"),
            ]
        ),
        .target(
            name: "RewardsInfrastructure",
            dependencies: [
                "RewardsDomain",
                .product(name: "CommonDomain", package: "Common"),
                .product(name: "CommonDTO", package: "Common"),
                .product(name: "Networking", package: "Networking"),
            ]
        ),
        .testTarget(
            name: "RewardsDomainTests",
            dependencies: [
                "RewardsDomain",
                .product(name: "CommonDomain", package: "Common"),
            ]
        ),
        .testTarget(
            name: "RewardsInfrastructureTests",
            dependencies: [
                "RewardsInfrastructure",
                .product(name: "CommonDomain", package: "Common"),
                .product(name: "CommonDTO", package: "Common"),
                .product(name: "Networking", package: "Networking"),
            ]
        ),
    ]
)
