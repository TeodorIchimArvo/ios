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
        VStack(spacing: 20) {            
            // Wealth source dropdown
            VStack(alignment: .leading, spacing: 8) {
                Text("Wealth Source")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.black)
                
                Button(action: {
                    showPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.wealthSource.isEmpty ? "Select Option" : viewModel.userData.wealthSource)
                            .font(.blinker(size: 16))
                            .foregroundColor(viewModel.userData.wealthSource.isEmpty ? .gray : .black)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.blinkerSemiBold(size: 12))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.filterBorderGray, lineWidth: 1)
                    )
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
