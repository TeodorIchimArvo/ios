//
//  EmployerAddressStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct EmployerAddressStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showCountryPicker: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {            
            // Country of employment
            VStack(alignment: .leading, spacing: 8) {
                Text("Country of employment")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showCountryPicker = true
                }) {
                    HStack {
                        if !viewModel.userData.countryOfEmployment.isEmpty {
                            Text("🇦🇪") // UAE flag as example
                                .font(.system(size: 16))
                        }
                        
                        Text(viewModel.userData.countryOfEmployment.isEmpty ? "Select Option" : viewModel.userData.countryOfEmployment)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.countryOfEmployment.isEmpty ? .gray : .black)
                        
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
            
            // Street address
            VStack(alignment: .leading, spacing: 8) {
                Text("Street address")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { viewModel.userData.employerAddress },
                        set: { viewModel.updateUserData(\.employerAddress, value: $0) }
                    ),
                    placeholder: "e.g, Parkway Residence"
                )
            }
            
            // Apartment/Floor/Unit
            VStack(alignment: .leading, spacing: 8) {
                Text("Apartment/Floor/Unit")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { "" }, // This would be a separate field in a real implementation
                        set: { _ in }
                    ),
                    placeholder: "e.g. Apt 5B"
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
        .sheet(isPresented: $showCountryPicker) {
            countryPickerSheet
        }
    }
    
    private var countryPickerSheet: some View {
        NavigationView {
            List(Country.sampleCountries) { country in
                Button(action: {
                    viewModel.updateUserData(\.countryOfEmployment, value: country.name)
                    showCountryPicker = false
                }) {
                    HStack {
                        Text(country.flag)
                            .font(.system(size: 20))
                        
                        Text(country.name)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text(country.phoneCode)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Country of Employment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showCountryPicker = false
                    }
                }
            }
        }
    }
}
