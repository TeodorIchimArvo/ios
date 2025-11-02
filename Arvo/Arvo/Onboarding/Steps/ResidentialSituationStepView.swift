//
//  ResidentialSituationStepView.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import DesignSystem

struct ResidentialSituationStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showPicker: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Choose option button
            Button(action: {
                showPicker = true
            }) {
                HStack {
                    Text(viewModel.userData.residentialSituation.isEmpty ? "Choose an option" : viewModel.userData.residentialSituation)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(viewModel.userData.residentialSituation.isEmpty ? .gray : .black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)

                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.filterBorderGray, lineWidth: 1)
                )
            }
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showPicker) {
            PickerSheet(
                items: DropdownOption.residentialSituationOptions,
                title: "Choose an option",
                isPresented: $showPicker,
                onSelect: { option in
                    viewModel.updateUserData(\.residentialSituation, value: option.title)
                }
            )
        }
    }
}

