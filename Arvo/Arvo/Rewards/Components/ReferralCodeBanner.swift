//
//  ReferralCodeBanner.swift
//  Arvo
//
//  Gradient banner inviting the user to share their referral code. The
//  copyable code chip is the only interactive child; the rest is copy.
//

import CommonDomain
import DesignSystem
import SwiftUI

struct ReferralCodeBanner: View {
    let code: String?
    let onCopy: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(NSLocalizedString("rewards.referral.title", comment: ""))
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)

            Text(bodyText)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            CopyableCodeChip(
                code: code ?? "",
                placeholder: NSLocalizedString("rewards.referral.placeholder", comment: ""),
                onCopy: onCopy
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.bannerPeach, Color.white],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
        )
        .cornerRadius(16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        }
    }

    // MARK: - Private

    /// Builds the banner body string by routing every monetary amount through
    /// `AmountFormatter` — the project-wide single source of truth for money
    /// strings (CLAUDE.md §"Money & currency formatting"). The `AED` literal
    /// lives in the locale string so the symbol/code can move in copy without
    /// a code change. Mirrors `HowToEarnSheet.invite.body`.
    private var bodyText: String {
        let reward = AmountFormatter.grouped(majorUnits: Double(ReferralProgramConstants.rewardAmountAed))
        let minimum = AmountFormatter.grouped(majorUnits: Double(ReferralProgramConstants.minimumInvestmentAed))
        let format = NSLocalizedString("rewards.referral.body", comment: "")
        return String(format: format, reward, minimum)
    }
}
