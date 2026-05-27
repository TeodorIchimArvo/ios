//
//  MilestoneIdentitySynthesizer.swift
//  RewardsInfrastructure
//
//  Single source of truth for `Milestone.id` synthesis. The wire format
//  doesn't carry an id per progress row, so the network mapper derives
//  one from `(category, tier)`. The sole reason to do this is SwiftUI
//  list-identity stability: cell reuse, animations and per-row state all
//  hinge on the id staying the same across decodes, so `UUID()` per
//  refresh is not an option.
//
//  Implementation is an RFC 4122 v5-style UUID: SHA-256 the
//  `"<categoryStableSeed>-<tier>"` seed (using `MilestoneCategory.stableSeed`
//  rather than `String(describing:)`, which the standard library does not
//  promise to keep stable across Swift releases), take the first 16 bytes,
//  then set the version (5) and variant (RFC 4122) bits. Same input → same
//  UUID, forever, with no hand-tuned byte literals to maintain.
//

import CryptoKit
import Foundation
import RewardsDomain

enum MilestoneIdentitySynthesizer {

    /// Synthesise a deterministic UUID for the milestone at the given
    /// `(category, tier)` pair.
    /// - Parameters:
    ///   - category: The milestone's achievement bucket.
    ///   - tier: The tier number (`MilestoneTier.rawValue`, i.e. 1...4).
    /// - Returns: A stable UUID seeded from the inputs.
    static func synthesize(category: MilestoneCategory, tier: Int) -> UUID {
        let seed = "\(category.stableSeed)-\(tier)"
        let digest = SHA256.hash(data: Data(seed.utf8))
        var bytes = Array(digest.prefix(16))
        // RFC 4122 v5: set the version nibble to 5 and the variant bits to 10xxxxxx.
        bytes[6] = (bytes[6] & 0x0F) | 0x50
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}
