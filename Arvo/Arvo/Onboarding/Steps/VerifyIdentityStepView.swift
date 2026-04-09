//
//  VerifyIdentityStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct VerifyIdentityStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("As a regulated platform, we need to verify your identity. Please have your passport and proof of address ready, this will only take a few minutes")
                .font(.blinker(size: 16))
                .foregroundColor(.gray)
                .multilineTextAlignment(.leading)

            Text("If you have multiple citizenships, just use one passport")
                .font(.blinker(size: 16))
                .foregroundColor(.gray)
                .multilineTextAlignment(.leading)

            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
    }
}
