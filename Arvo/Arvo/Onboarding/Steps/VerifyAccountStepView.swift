//
//  VerifyAccountStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct VerifyAccountStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showDocumentPicker: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {            
            // Explanation
            Text("Financial regulations require us to verify your address before you can invest. This helps protect your investment and allows us to register you as the legal owner of each property you invest in.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            // Document type selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Document Type")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Button(action: {
                    showDocumentPicker = true
                }) {
                    HStack {
                        Text(viewModel.userData.documentType)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.black)
                        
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
            
            // Upload area
            uploadArea
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showDocumentPicker) {
            documentTypePickerSheet
        }
    }
    
    private var uploadArea: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.badge.plus")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(Color.primaryOrange)
            
            Text("Upload Document")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
            
            Text("Tap to select a document from your device")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 135)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.filterBorderGray, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [5]))
        )
        .onTapGesture {
            // Handle document upload
            viewModel.handleAction(.startVerification)
        }
    }
    
    private var documentTypePickerSheet: some View {
        NavigationView {
            List(DropdownOption.documentTypeOptions) { option in
                Button(action: {
                    viewModel.updateUserData(\.documentType, value: option.title)
                    showDocumentPicker = false
                }) {
                    HStack {
                        Text(option.title)
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Document Type")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showDocumentPicker = false
                    }
                }
            }
        }
    }
}
