//
//  MilestoneMapperTests.swift
//  RewardsInfrastructureTests
//

import CommonDTO
import CommonDomain
import XCTest
import Networking
import RewardsDomain
@testable import RewardsInfrastructure

final class MilestoneMapperTests: XCTestCase {

    // MARK: - Category mapping

    func test_map_propertiesInvested_populatesCountUnit() throws {
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .propertiesInvested,
            tier: 2,
            currentCount: 4,
            thresholdCount: 5
        )))
        XCTAssertEqual(milestone.category, .propertyCount)
        XCTAssertEqual(milestone.progress.unit, .count)
        XCTAssertEqual(milestone.progress.current, 4)
        XCTAssertEqual(milestone.progress.target, 5)
    }

    func test_map_referrals_populatesCountUnit() throws {
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .referrals,
            tier: 1,
            currentCount: 2,
            thresholdCount: 5
        )))
        XCTAssertEqual(milestone.category, .referrals)
        XCTAssertEqual(milestone.progress.unit, .count)
    }

    func test_map_cashInvested_populatesCurrencyUnit_majorAed() throws {
        // 5_000_00 fils == AED 5,000
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .cashInvested,
            tier: 1,
            currentAmountMinor: 500_000,
            thresholdAmountMinor: 5_000_000
        )))
        XCTAssertEqual(milestone.category, .capitalTier)
        XCTAssertEqual(milestone.progress.unit, .currency)
        XCTAssertEqual(milestone.progress.current, 5_000)
        XCTAssertEqual(milestone.progress.target, 50_000)
    }

    func test_map_cashInvested_nullCurrentAmount_treatedAsZero() throws {
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .cashInvested,
            tier: 1,
            currentAmountMinor: nil,
            thresholdAmountMinor: 5_000_000
        )))
        XCTAssertEqual(milestone.progress.current, 0)
    }

    func test_map_cashInvested_fractionalAed_preservesPrecisionEndToEnd() throws {
        // 12_345_67 fils == AED 12,345.67. The exact value must reach
        // `MilestoneProgress.current` as `Decimal(12_345.67)` with no
        // binary-float drift — a Double round-trip would land on something
        // like 12345.669999999998.
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .cashInvested,
            tier: 2,
            currentAmountMinor: 12_345_67,
            thresholdAmountMinor: 50_000_00
        )))
        XCTAssertEqual(milestone.progress.current, Decimal(string: "12345.67"))
        XCTAssertEqual(milestone.progress.target, Decimal(string: "50000"))
    }

    // MARK: - Status derivation

    func test_map_achievedTrue_statusCompleted() throws {
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .referrals,
            tier: 1,
            currentCount: 5,
            thresholdCount: 5,
            achieved: true
        )))
        XCTAssertEqual(milestone.status, .completed)
    }

    func test_map_achievedFalseProgressZero_statusLocked() throws {
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .referrals,
            tier: 2,
            currentCount: 0,
            thresholdCount: 10,
            achieved: false
        )))
        XCTAssertEqual(milestone.status, .locked)
    }

    func test_map_achievedFalseProgressNonZero_statusInProgress() throws {
        let milestone = try XCTUnwrap(MilestoneMapper.map(progress(
            category: .referrals,
            tier: 2,
            currentCount: 3,
            thresholdCount: 10,
            achieved: false
        )))
        XCTAssertEqual(milestone.status, .inProgress)
    }

    // MARK: - Drop rules

    func test_map_tierOutsideOneToFour_returnsNil() {
        XCTAssertNil(MilestoneMapper.map(progress(category: .referrals, tier: 0)))
        XCTAssertNil(MilestoneMapper.map(progress(category: .referrals, tier: 5)))
    }

    // MARK: - Identity

    func test_map_synthesisedIdIsStableAcrossInvocations() throws {
        let first = try XCTUnwrap(MilestoneMapper.map(progress(category: .referrals, tier: 2)))
        let second = try XCTUnwrap(MilestoneMapper.map(progress(category: .referrals, tier: 2)))
        XCTAssertEqual(first.id, second.id, "Synthesised ids must be deterministic for the same (category, tier)")
    }

    func test_synthesiser_isUniqueAcrossEveryCategoryTier() {
        let categories: [MilestoneCategory] = [.propertyCount, .referrals, .capitalTier]
        let tiers = 1...4
        var ids: Set<UUID> = []
        for category in categories {
            for tier in tiers {
                let id = MilestoneIdentitySynthesizer.synthesize(category: category, tier: tier)
                XCTAssertTrue(ids.insert(id).inserted, "Duplicate id for (\(category), tier \(tier))")
            }
        }
        XCTAssertEqual(ids.count, 12, "3 categories × 4 tiers must yield 12 unique ids")
    }

    func test_synthesiser_pinsExactUuidsForEveryCategoryTier() {
        // Regression: any future change to the seed string, hash, or
        // version/variant bits regenerates `Milestone.id` for every
        // previously-issued milestone and kills SwiftUI list identity.
        // These UUIDs were captured from the SHA-256 v5 implementation
        // seeded by `"<category.stableSeed>-<tier>"`; if this test fails,
        // it means the synthesis algorithm changed.
        let expected: [(MilestoneCategory, Int, String)] = [
            (.propertyCount, 1, "9D0B6B67-E1DD-51E0-99B0-C53C9E99B5F0"),
            (.propertyCount, 2, "3013C808-1285-588F-B455-82DAFEF1AF75"),
            (.propertyCount, 3, "C4778660-0BC2-5BF2-A68F-9924EFBE0CC9"),
            (.propertyCount, 4, "387B6AC6-FE4D-5B8A-93E9-99F67CCBC09E"),
            (.referrals, 1, "1BDCEB2D-62BC-53B0-929D-993909AFD6A2"),
            (.referrals, 2, "55725AE8-441B-5FCC-B21A-698481F7FF2A"),
            (.referrals, 3, "81C7077C-4546-5F41-85F9-4036D76ED432"),
            (.referrals, 4, "30D3F491-7099-54AD-86E8-7E3502578EA2"),
            (.capitalTier, 1, "20FE456C-1009-529F-8A6E-EF6E7A4E39BE"),
            (.capitalTier, 2, "A85A4536-C20C-585E-8D24-2CAD049A5F07"),
            (.capitalTier, 3, "A706B5BF-AE19-54F3-BDFF-0463967B6FA4"),
            (.capitalTier, 4, "56881D91-D23D-5F17-ABC1-E0938257A4B9")
        ]
        for (category, tier, expectedUuidString) in expected {
            let id = MilestoneIdentitySynthesizer.synthesize(category: category, tier: tier)
            XCTAssertEqual(
                id.uuidString,
                expectedUuidString,
                "Pinned UUID for (\(category), tier \(tier)) drifted — this breaks SwiftUI list identity for every existing client."
            )
        }
    }

    // MARK: - Collection mapping

    func test_mapResponse_flattensCategoriesPreservingOrder() {
        let response = RewardsMilestonesResponse(categories: [
            MilestoneCategoryGroup(category: .referrals, tiers: [
                progress(category: .referrals, tier: 1),
                progress(category: .referrals, tier: 2)
            ]),
            MilestoneCategoryGroup(category: .propertiesInvested, tiers: [
                progress(category: .propertiesInvested, tier: 1)
            ])
        ])

        let milestones = MilestoneMapper.map(response)

        XCTAssertEqual(milestones.count, 3)
        XCTAssertEqual(milestones[0].category, .referrals)
        XCTAssertEqual(milestones[0].tier, .tier1)
        XCTAssertEqual(milestones[2].category, .propertyCount)
    }

    // MARK: - Helpers

    private func progress(
        category: AchievementCategory,
        tier: Int,
        currentCount: Int64? = nil,
        thresholdCount: Int64? = nil,
        currentAmountMinor: Int64? = nil,
        thresholdAmountMinor: Int64? = nil,
        rewardMinor: Int64 = 10_000,
        achieved: Bool = false
    ) -> MilestoneProgressResponse {
        MilestoneProgressResponse(
            category: category,
            tier: tier,
            name: "Tier \(tier)",
            thresholdCount: thresholdCount,
            thresholdAmount: thresholdAmountMinor.map { MoneyValue(minorAmount: $0, currency: "AED") },
            currentCount: currentCount,
            currentAmount: currentAmountMinor.map { MoneyValue(minorAmount: $0, currency: "AED") },
            rewardAmount: MoneyValue(minorAmount: rewardMinor, currency: "AED"),
            achieved: achieved
        )
    }
}
