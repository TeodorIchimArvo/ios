//
//  HowToEarnSheet.swift
//  Arvo
//
//  Bottom-sheet content that explains the three ways to earn rewards.
//  Built on top of the reusable `IconStepListSheet` component.
//

import CommonDomain
import DesignSystem
import SwiftUI

struct HowToEarnSheet: View {
    let onDismiss: () -> Void

    var body: some View {
        IconStepListSheet(
            title: NSLocalizedString("rewards.howToEarn.title", comment: ""),
            steps: Self.steps,
            dismissTitle: NSLocalizedString("rewards.howToEarn.dismiss", comment: ""),
            onDismiss: onDismiss
        )
    }

    // MARK: - Private

    private static var steps: [IconStepListSheet.Step] {
        [
            IconStepListSheet.Step(
                icon: Image(systemName: "checkmark.shield"),
                iconTint: Color.primaryOrange,
                title: NSLocalizedString("rewards.howToEarn.verify.title", comment: ""),
                detail: NSLocalizedString("rewards.howToEarn.verify.body", comment: "")
            ),
            IconStepListSheet.Step(
                icon: Image(systemName: "house"),
                iconTint: Color.stateInformationBase,
                title: NSLocalizedString("rewards.howToEarn.invest.title", comment: ""),
                detail: NSLocalizedString("rewards.howToEarn.invest.body", comment: "")
            ),
            IconStepListSheet.Step(
                icon: Image(systemName: "person.2"),
                iconTint: Color.primaryGreen,
                title: NSLocalizedString("rewards.howToEarn.invite.title", comment: ""),
                detail: String(
                    format: NSLocalizedString("rewards.howToEarn.invite.body", comment: ""),
                    AmountFormatter.grouped(majorUnits: Double(ReferralProgramConstants.rewardAmountAed)),
                    AmountFormatter.grouped(majorUnits: Double(ReferralProgramConstants.minimumInvestmentAed))
                )
            )
        ]
    }
}
