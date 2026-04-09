//
//  WealthSourceStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct WealthSourceStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showPicker: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Wealth source dropdown
            VStack(alignment: .leading, spacing: 6) {
                KYCFieldLabel(text: "Wealth Source")
                KYCDropdownButton(
                    value: viewModel.userData.wealthSource,
                    placeholder: "Select Option"
                ) {
                    showPicker = true
                }
            }

            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showPicker) {
            PickerSheet(
                items: DropdownOption.wealthSourceOptions,
                title: "Wealth Source",
                isPresented: $showPicker,
                onSelect: { option in
                    viewModel.updateUserData(\.wealthSource, value: option.title)
                }
            )
        }
    }
}
