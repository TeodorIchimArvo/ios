//
//  WorkDetailsStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct WorkDetailsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showIndustryPicker: Bool = false
    @State private var showJobTitlePicker: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {            
            // Employment industry
            VStack(alignment: .leading, spacing: 8) {
                Text("What is your employment industry?")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showIndustryPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.employmentIndustry.isEmpty ? "Select Option" : viewModel.userData.employmentIndustry)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.employmentIndustry.isEmpty ? .gray : .black)
                        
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
            
            // Job title
            VStack(alignment: .leading, spacing: 8) {
                Text("What is your job title?")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { viewModel.userData.jobTitle },
                        set: { viewModel.updateUserData(\.jobTitle, value: $0) }
                    ),
                    placeholder: "Enter your job title"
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
        .sheet(isPresented: $showIndustryPicker) {
            industryPickerSheet
        }
    }
    
    private var industryPickerSheet: some View {
        NavigationView {
            List(DropdownOption.employmentIndustryOptions) { option in
                Button(action: {
                    viewModel.updateUserData(\.employmentIndustry, value: option.title)
                    showIndustryPicker = false
                }) {
                    HStack {
                        Text(option.title)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Employment Industry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showIndustryPicker = false
                    }
                }
            }
        }
    }
}
