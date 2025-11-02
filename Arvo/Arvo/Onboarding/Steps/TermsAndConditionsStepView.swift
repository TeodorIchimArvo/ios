//
//  TermsAndConditionsStepView.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import DesignSystem

struct TermsAndConditionsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Section 1
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What is Lorem Ipsum?")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text("""
                        Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum.
                        """)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.darkGray)
                            .lineSpacing(4)
                    }
                    
                    // Section 2
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What is Lorem Ipsum?")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text("""
                        Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum....
                        """)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.darkGray)
                            .lineSpacing(4)
                    }
                }
                .padding(.vertical, 20)
            }
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
    }
}

