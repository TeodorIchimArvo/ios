//
//  PhoneNumberStepView.swift
//  Arvo
//
//  Created for KYC verification flow - phone number for added security.
//

import SwiftUI
import DesignSystem

struct PhoneNumberStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 20) {
            // Phone number input with country code
            PhoneNumberInput(
                phoneNumber: Binding(
                    get: { viewModel.userData.phoneNumber },
                    set: { viewModel.updateUserData(\.phoneNumber, value: $0) }
                ),
                phonePlaceholder: "Phone Number",
                countryPickerTitle: "Select Country",
                doneButtonText: "Done",
                defaultCountry: Country.sampleCountries.first ?? Country(name: "UAE", code: "AE", flag: "\u{1F1E6}\u{1F1EA}", phoneCode: "+971")
            )
            .frame(height: 44)

            // Error message
            if let errorMessage = viewModel.errorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.primaryOrange)

                    Text(errorMessage)
                        .font(.blinker(size: 14))
                        .foregroundColor(.primaryOrange)
                        .multilineTextAlignment(.leading)

                    Spacer()
                }
                .padding(.horizontal, 4)
            }
        }
    }
}
