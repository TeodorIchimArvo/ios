//
//  RewardsFAQSection.swift
//  Arvo
//
//  Localized rewards FAQ list. Wraps `FAQAccordion` with four hard-coded
//  rewards questions backed by `Localizable.strings`. Item ids are pinned
//  literal UUIDs held in a `static let` so they outlive every parent
//  re-render — `FAQAccordion.Item` makes `id` explicit (no default) to
//  prevent callers from accidentally regenerating UUIDs inline.
//

import DesignSystem
import Foundation
import SwiftUI

struct RewardsFAQSection: View {
    var body: some View {
        FAQAccordion(items: Self.items)
    }

    // MARK: - Private

    /// Pinned stable ids. `force_unwrap` allowed: the strings are literals
    /// and have unit-test-equivalent coverage at compile time (a malformed
    /// UUID literal would crash at first use, surfacing immediately).
    private static let items: [FAQAccordion.Item] = [
        FAQAccordion.Item(
            id: UUID(uuidString: "B4C4F0F1-0000-0000-0000-000000000001")!,
            question: NSLocalizedString("rewards.faq.referralsHowWork.question", comment: ""),
            answer: NSLocalizedString("rewards.faq.referralsHowWork.answer", comment: "")
        ),
        FAQAccordion.Item(
            id: UUID(uuidString: "B4C4F0F1-0000-0000-0000-000000000002")!,
            question: NSLocalizedString("rewards.faq.milestonesHowWork.question", comment: ""),
            answer: NSLocalizedString("rewards.faq.milestonesHowWork.answer", comment: "")
        ),
        FAQAccordion.Item(
            id: UUID(uuidString: "B4C4F0F1-0000-0000-0000-000000000003")!,
            question: NSLocalizedString("rewards.faq.canIWithdraw.question", comment: ""),
            answer: NSLocalizedString("rewards.faq.canIWithdraw.answer", comment: "")
        ),
        FAQAccordion.Item(
            id: UUID(uuidString: "B4C4F0F1-0000-0000-0000-000000000004")!,
            question: NSLocalizedString("rewards.faq.rewardsExpire.question", comment: ""),
            answer: NSLocalizedString("rewards.faq.rewardsExpire.answer", comment: "")
        )
    ]
}
