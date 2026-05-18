//
//  TaxIdentificationStepView.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct TaxIdentificationStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                KYCFieldLabel(text: "Tax Identification Number (TIN)")
                KYCTextInput(
                    text: Binding(
                        get: { viewModel.userData.taxIdentificationNumber },
                        set: { viewModel.updateUserData(\.taxIdentificationNumber, value: $0) }
                    ),
                    placeholder: "e.g. 123-45-6789"
                )
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
    }
}
