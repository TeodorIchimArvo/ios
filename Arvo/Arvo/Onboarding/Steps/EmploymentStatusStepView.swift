//
//  EmploymentStatusStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct EmploymentStatusStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showPicker: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Employment status dropdown
            VStack(alignment: .leading, spacing: 8) {
                Text("What is your employment status?")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.employmentStatus.isEmpty ? "Select Option" : viewModel.userData.employmentStatus)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.employmentStatus.isEmpty ? .gray : .black)
                        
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
            employmentStatusPickerSheet
        }
    }
    
    private var employmentStatusPickerSheet: some View {
        NavigationView {
            List(DropdownOption.employmentStatusOptions) { option in
                Button(action: {
                    viewModel.updateUserData(\.employmentStatus, value: option.title)
                    showPicker = false
                }) {
                    HStack {
                        Text(option.title)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Employment Status")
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
