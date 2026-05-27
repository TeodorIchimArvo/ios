// swift-tools-version: 5.9
//
//  Rewards
//
//  Loyalty / referral / milestone surface. The package starts with the
//  pure-Swift `RewardsDomain` core (entities, value objects, ports, use
//  cases). The `RewardsInfrastructure` adapter layer is added in a
//  follow-up PR once the domain is reviewed in isolation.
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
    ],
    dependencies: [
        .package(path: "../Common"),
    ],
    targets: [
        .target(
            name: "RewardsDomain",
            dependencies: [
                .product(name: "CommonDomain", package: "Common"),
            ]
        ),
        .testTarget(
            name: "RewardsDomainTests",
            dependencies: [
                "RewardsDomain",
                .product(name: "CommonDomain", package: "Common"),
            ]
        ),
    ]
)
