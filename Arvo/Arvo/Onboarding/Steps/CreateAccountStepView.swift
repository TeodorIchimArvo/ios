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
    @StateObject private var countryService = CountryService.shared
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
        .padding(.bottom, 20)
        .sheet(isPresented: $showDatePicker) {
            datePickerSheet
        }
        .sheet(isPresented: $showCitizenshipPicker) {
            if countryService.isLoading {
                ProgressView("Loading countries...")
                    .padding()
            } else {
                PickerSheet(
                    items: countryService.countries,
                    title: "Citizenship",
                    isPresented: $showCitizenshipPicker,
                    onSelect: { country in
                        viewModel.updateUserData(\.citizenship, value: country.name)
                    }
                )
            }
        }
        .sheet(isPresented: $showResidencyPicker) {
            if countryService.isLoading {
                ProgressView("Loading countries...")
                    .padding()
            } else {
                PickerSheet(
                    items: countryService.countries,
                    title: "Residency",
                    isPresented: $showResidencyPicker,
                    onSelect: { country in
                        viewModel.updateUserData(\.residency, value: country.name)
                    }
                )
            }
        }
        .onAppear {
            if countryService.countries.isEmpty {
                Task {
                    await countryService.loadCountries()
                }
            }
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
            .labelsHidden()
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            datePickerHeight = geometry.size.height + 44 + 50
                        }
                        .onChange(of: geometry.size.height) { _, newHeight in
                            datePickerHeight = newHeight + 44 + 50
                        }
                        .preference(key: DatePickerHeightKey.self, value: geometry.size.height)
                }
            )
            .navigationTitle("Date of Birth")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showDatePicker = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showDatePicker = false
                    }) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.primaryOrange)
                    }
                }
            }
            .onPreferenceChange(DatePickerHeightKey.self) { height in
                // Calculate total height: content + navigation bar (44) + safe area top (50)
                datePickerHeight = height + 44 + 50
            }
        }
        .presentationDetents([.height(datePickerHeight)])
        .presentationDragIndicator(.visible)
    }
    
    @State private var datePickerHeight: CGFloat = 300
}

private struct DatePickerHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}










