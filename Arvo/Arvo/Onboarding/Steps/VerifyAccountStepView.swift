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
            // Show success state if verification is complete
            if viewModel.userData.isAddressVerified {
                successStateView
            } else {
                // Instruction text
                Text(instructionText)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // Document cards based on residential situation
                VStack(spacing: 16) {
                    ForEach(requiredDocuments, id: \.title) { document in
                        documentCard(
                            title: document.title,
                            description: document.description,
                            showExample: true
                        )
                    }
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
    }
    
    private var successStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(.green)
            
            Text("Address verification completed successfully!")
                .font(.blinkerBold(size: 18))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
            
            Text("You can now proceed to the next step.")
                .font(.blinker(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
    
    private var instructionText: String {
        let situation = viewModel.userData.residentialSituation
        
        if situation.contains("not the registered tenant") {
            return "Upload the 3 following documents under the name of the registered tenant of the property where you reside"
        } else {
            return "Upload one of the following documents"
        }
    }
    
    private var requiredDocuments: [(title: String, description: String)] {
        let situation = viewModel.userData.residentialSituation
        
        if situation.contains("own home") {
            return [
                ("Bank or Credit Card Statement", "A document issued by a financial institution in the last 3 months, which includes a full address, issue date and full name of the receiver."),
                ("Lease or Tenancy Contract", "A contract or document of rental between a property owner and a renter, which includes a full address and a full name of the tenant."),
                ("Utility or Telecom Bill", "A document issued by a utilities or telecoms company in the last 3 months, which includes a full address, issue date and full name of the receiver.")
            ]
        } else if situation.contains("registered tenant") {
            return [
                ("Bank or Credit Card Statement", "A document issued by a financial institution in the last 3 months, which includes a full address, issue date and full name of the receiver."),
                ("Title Deed", "A legal document that proves ownership of a residential property, which includes a full address and full name of a tenant. Commercial or agricultural properties are not acceptable."),
                ("Utility or Telecom Bill", "A document issued by a utilities or telecoms company in the last 3 months, which includes a full address, issue date and full name of the receiver.")
            ]
        } else if situation.contains("not the registered tenant") {
            return [
                ("Lease or Tenancy Contract", "A contract or document of rental between a property owner and a renter, which includes a full address and a full name of the tenant."),
                ("Utility or Telecom Bill", "A document issued by a utilities or telecoms company in the last 3 months, which includes a full address, issue date and full name of the receiver."),
                ("No Objections Certificate", "Letter from the owner or renter stating that they have no objection to your tenancy."),
                ("Government Issued ID", "Government issued identification document for the registered tenant of the property that you reside in, such as a passport, national ID or driving license")
            ]
        } else if situation.contains("hotel apartment") {
            return [
                ("Hotel Tenancy Contract", "A document or contract of agreement between a hotel operator and a tenant for a stay of 3 months or more, which includes the name of the hotel or hotel operator, a full address, issue date anf a full name of a tenant."),
                ("Letter from the Hotel", "A formal letter from the hotel where you are staying which outlines the name of the hotel or hotel operator, the issue date for the letter, the full name of the guest, the full address of the hotel, and the check-in and check out dates. The total stay must be for 3 months or more.")
            ]
        } else if situation.contains("company sponsored") {
            return [
                ("Bank or Credit Card Statement", "A document issued by a financial institution in the last 3 months, which includes a full address, issue date and full name of the receiver."),
                ("Company Housing Document or Letter", "A document or letter from a company on behalf of their employee if they are taking responsibility for your accommodation. The document or letter must include a full address, the issue date for the letter and the full name of the employee."),
                ("Utility or Telecom Bill", "A document issued by a utilities or telecoms company in the last 3 months, which includes a full address, issue date and full name of the receiver.")
            ]
        } else {
            return [
                ("Bank or Credit Card Statement", "A document issued by a financial institution in the last 3 months, which includes a full address, issue date and full name of the receiver."),
                ("Utility or Telecom Bill", "A document issued by a utilities or telecoms company in the last 3 months, which includes a full address, issue date and full name of the receiver."),
                ("Lease or Tenancy Contract", "A contract or document of rental between a property owner and a renter, which includes a full address and a full name of the tenant.")
            ]
        }
    }
    
    private func documentCard(title: String, description: String, showExample: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.black)
                
                Spacer()
                
                if showExample {
                    HStack(spacing: 4) {
                        Text("Example")
                            .font(.blinker(size: 14))
                            .foregroundColor(.gray)
                        Image(systemName: "arrow.up.right")
                            .font(.blinker(size: 12))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Text(description)
                .font(.blinker(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.filterBorderGray, lineWidth: 1)
        )
    }
}
