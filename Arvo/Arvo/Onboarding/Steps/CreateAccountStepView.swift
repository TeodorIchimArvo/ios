//
//  CreateAccountStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct CreateAccountStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showDatePicker: Bool = false
    @State private var showCitizenshipPicker: Bool = false
    @State private var showResidencyPicker: Bool = false
    
    var body: some View {
        VStack(spacing: 16) {
            // First Name
            VStack(alignment: .leading, spacing: 8) {
                Text("First Name")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { viewModel.userData.firstName },
                        set: { viewModel.updateUserData(\.firstName, value: $0) }
                    ),
                    placeholder: "First Name"
                )
            }
            
            // Last Name
            VStack(alignment: .leading, spacing: 8) {
                Text("Last Name")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { viewModel.userData.lastName },
                        set: { viewModel.updateUserData(\.lastName, value: $0) }
                    ),
                    placeholder: "Last Name"
                )
            }
            
            // Email (pre-filled)
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { viewModel.userData.email },
                        set: { viewModel.updateUserData(\.email, value: $0) }
                    ),
                    placeholder: "Email"
                )
            }
            
            // Phone Number
            VStack(alignment: .leading, spacing: 8) {
                Text("Phone Number")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                PhoneNumberInput(
                    phoneNumber: Binding(
                        get: { viewModel.userData.phoneNumber },
                        set: { viewModel.updateUserData(\.phoneNumber, value: $0) }
                    ),
                    phonePlaceholder: "Phone Number",
                    countryPickerTitle: "Select Country",
                    doneButtonText: "Done",
                    defaultCountry: Country.sampleCountries.first ?? Country(name: "UAE", code: "AE", flag: "🇦🇪", phoneCode: "+971")
                )
            }
            
            // Date of Birth
            VStack(alignment: .leading, spacing: 8) {
                Text("Date of Birth")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showDatePicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.dateOfBirth.isEmpty ? "Date of Birth" : viewModel.userData.dateOfBirth)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.dateOfBirth.isEmpty ? .gray : .black)
                        
                        Spacer()
                        
                        Image(systemName: "calendar")
                            .font(.system(size: 16, weight: .medium))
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
            
            // Citizenship
            VStack(alignment: .leading, spacing: 8) {
                Text("Citizenship")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showCitizenshipPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.citizenship.isEmpty ? "Citizenship" : viewModel.userData.citizenship)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.citizenship.isEmpty ? .gray : .black)
                        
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
            
            // Residency
            VStack(alignment: .leading, spacing: 8) {
                Text("Residency")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showResidencyPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.residency.isEmpty ? "Residency" : viewModel.userData.residency)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(viewModel.userData.residency.isEmpty ? .gray : .black)
                        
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
        .sheet(isPresented: $showDatePicker) {
            datePickerSheet
        }
        .sheet(isPresented: $showCitizenshipPicker) {
            citizenshipPickerSheet
        }
        .sheet(isPresented: $showResidencyPicker) {
            residencyPickerSheet
        }
    }
    
    private var datePickerSheet: some View {
        NavigationView {
            DatePicker(
                "Date of Birth",
                selection: Binding(
                    get: { 
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd"
                        return formatter.date(from: viewModel.userData.dateOfBirth) ?? Date()
                    },
                    set: { date in
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd"
                        viewModel.updateUserData(\.dateOfBirth, value: formatter.string(from: date))
                    }
                ),
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .navigationTitle("Date of Birth")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showDatePicker = false
                    }
                }
            }
        }
    }
    
    private var citizenshipPickerSheet: some View {
        NavigationView {
            List(DropdownOption.citizenshipOptions) { option in
                Button(action: {
                    viewModel.updateUserData(\.citizenship, value: option.title)
                    showCitizenshipPicker = false
                }) {
                    HStack {
                        Text(option.title)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Citizenship")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showCitizenshipPicker = false
                    }
                }
            }
        }
    }
    
    private var residencyPickerSheet: some View {
        NavigationView {
            List(DropdownOption.citizenshipOptions) { option in
                Button(action: {
                    viewModel.updateUserData(\.residency, value: option.title)
                    showResidencyPicker = false
                }) {
                    HStack {
                        Text(option.title)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Residency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showResidencyPicker = false
                    }
                }
            }
        }
    }
}
