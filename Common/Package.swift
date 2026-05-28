// swift-tools-version: 5.9
//
//  Common
//
//  Cross-package primitives shared between every feature SPM. Two products:
//
//    • CommonDomain — pure-Swift value objects with no framework dependency,
//      consumed by every *Domain* target (PaymentsDomain, RewardsDomain, …).
//
//    • CommonDTO    — Codable transport models that mirror the backend wire
//      format. Consumed by Networking and by each *Infrastructure* target so
//      mapper code can convert directly without re-declaring the shapes.
//
//    • CommonLogging — framework-light logging façade (`AppLog`) over Apple's
//      unified logging system (`os.Logger`). Consumed anywhere a module needs
//      to emit diagnostics without scattering raw `print` (which leaks to
//      syslog in release). Depends only on `os` + `Foundation`.
//
//  All products are linked **dynamically** (`type: .dynamic`) so the
//  Arvo app embeds a single shared copy of these symbols rather than
//  duplicating them across every static feature framework.
//

import PackageDescription

let package = Package(
    name: "Common",
    platforms: [
        .iOS(.v17),
        .macOS(.v10_15)
    ],
    products: [
        .library(name: "CommonDomain", type: .dynamic, targets: ["CommonDomain"]),
        .library(name: "CommonDTO", type: .dynamic, targets: ["CommonDTO"]),
        .library(name: "CommonLogging", type: .dynamic, targets: ["CommonLogging"]),
    ],
    dependencies: [],
    targets: [
        .target(name: "CommonDomain"),
        .target(name: "CommonDTO"),
        .target(name: "CommonLogging"),
        .testTarget(name: "CommonDomainTests", dependencies: ["CommonDomain"]),
        .testTarget(name: "CommonDTOTests", dependencies: ["CommonDTO"]),
        .testTarget(name: "CommonLoggingTests", dependencies: ["CommonLogging"]),
    ]
)
