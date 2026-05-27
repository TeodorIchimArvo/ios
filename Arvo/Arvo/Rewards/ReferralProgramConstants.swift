//
//  ReferralProgramConstants.swift
//  Arvo
//
//  Hardcoded business-rule constants for the referral program. Used to fill
//  the AED amounts in copy that mentions the reward / minimum-investment
//  thresholds (referral banner, "How to Earn" sheet). Will move to a
//  backend-driven configuration once that endpoint exists.
//

import Foundation

enum ReferralProgramConstants {
    /// AED reward credited to both the referrer and the referred user once
    /// the referred user completes their first qualifying investment.
    static let rewardAmountAed: Int = 150

    /// Minimum AED investment that qualifies a referral as successful.
    static let minimumInvestmentAed: Int = 500
}
