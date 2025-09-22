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
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.wealthSource.isEmpty ? "Select Option" : viewModel.userData.wealthSource)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.wealthSource.isEmpty ? .gray : .black)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .medium))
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
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showPicker) {
            wealthSourcePickerSheet
        }
    }
    
    private var wealthSourcePickerSheet: some View {
        NavigationView {
            List(DropdownOption.wealthSourceOptions) { option in
                Button(action: {
                    viewModel.updateUserData(\.wealthSource, value: option.title)
                    showPicker = false
                }) {
                    HStack {
                        Text(option.title)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Wealth Source")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showPicker = false
                    }
                }
            }
        }
    }
}
