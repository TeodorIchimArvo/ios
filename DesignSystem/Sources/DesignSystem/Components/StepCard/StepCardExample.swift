//
//  StepCardExample.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

public struct StepCardExample: View {
    public init() {}
    
    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Investment Process Carousel
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Investment Process")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        StepCardCarousel(
                            models: investmentProcessModels,
                            actions: investmentProcessActions
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Onboarding Steps
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Onboarding Steps")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        StepCardCarousel(
                            models: onboardingModels,
                            actions: onboardingActions
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Individual Step Cards
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Individual Step Cards")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        VStack(spacing: 16) {
                            StepCard(
                                model: StepCardModel(
                                    stepNumber: 1,
                                    totalSteps: 3,
                                    stepIndicatorText: "Step 1/3",
                                    description: "Complete your profile and verify your identity to get started with your investment journey.",
                                    actionButtonText: "Complete Profile",
                                    isActionEnabled: true,
                                    illustration: "step-card-steps"
                                ),
                                action: StepCardAction {
                                    print("Complete Profile tapped")
                                }
                            )
                            
                            StepCard(
                                model: StepCardModel(
                                    stepNumber: 2,
                                    totalSteps: 3,
                                    stepIndicatorText: "Step 2/3",
                                    description: "Choose your investment amount and select from our curated property portfolio.",
                                    actionButtonText: "Select Property",
                                    isActionEnabled: true,
                                    illustration: "step-card-map"
                                ),
                                action: StepCardAction {
                                    print("Select Property tapped")
                                }
                            )
                            
                            StepCard(
                                model: StepCardModel(
                                    stepNumber: 3,
                                    totalSteps: 3,
                                    stepIndicatorText: "Step 3/3",
                                    description: "Review and confirm your investment details before finalizing your commitment.",
                                    actionButtonText: "Review Investment",
                                    isActionEnabled: false,
                                    tipText: "Complete previous steps first",
                                    illustration: "step-card-agreement"
                                )
                            )
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
                .padding()
            }
            .background(Color(.secondaryGray))
            .navigationTitle("Step Card Examples")
        }
    }
    
    // MARK: - Sample Data
    
    private var investmentProcessModels: [StepCardModel] {
        [
            StepCardModel(
                stepNumber: 1,
                totalSteps: 4,
                stepIndicatorText: "Step 1/4",
                description: "Stay informed with the Property Timeline— where every key update, including commercial developments, is posted in real time.",
                actionButtonText: "View Timeline",
                isActionEnabled: true,
                illustration: "step-card-calendar"
            ),
            StepCardModel(
                stepNumber: 2,
                totalSteps: 4,
                stepIndicatorText: "Step 2/4",
                description: "Track your SPV's financials— including cash balance and rental collections— at any time. Total transparency guaranteed.",
                actionButtonText: "Track Here",
                isActionEnabled: true,
                illustration: "step-card-growth"
            ),
            StepCardModel(
                stepNumber: 3,
                totalSteps: 4,
                stepIndicatorText: "Step 3/4",
                description: "Chat with your investment partners and align on strategies, returns, and exit timing.",
                actionButtonText: "Open WhatsApp Chat",
                isActionEnabled: true,
                illustration: "step-card-calendar-with-bubbles"
            ),
            StepCardModel(
                stepNumber: 4,
                totalSteps: 4,
                stepIndicatorText: "Step 4/4",
                description: "Collaborate with your partners to assess the market and property valuation before deciding on your exit strategy. While we recommend holding for 5 years, early exit proposals are allowed after a minimum of 1 year.",
                actionButtonText: "Property Forum",
                isActionEnabled: false,
                tipText: "Available 1 Year\nafter property\nfunding",
                illustration: "step-card-agreement"
            )
        ]
    }
    
    private var investmentProcessActions: [StepCardAction?] {
        [
            StepCardAction { print("View Timeline tapped") },
            StepCardAction { print("Track Here tapped") },
            StepCardAction { print("Open WhatsApp Chat tapped") },
            nil // No action for disabled step
        ]
    }
    
    private var onboardingModels: [StepCardModel] {
        [
            StepCardModel(
                stepNumber: 1,
                totalSteps: 3,
                stepIndicatorText: "Step 1/3",
                description: "Create your account and verify your email address to get started.",
                actionButtonText: "Create Account",
                isActionEnabled: true,
                illustration: "step-card-steps"
            ),
            StepCardModel(
                stepNumber: 2,
                totalSteps: 3,
                stepIndicatorText: "Step 2/3",
                description: "Complete your KYC verification to ensure compliance with regulations.",
                actionButtonText: "Verify Identity",
                isActionEnabled: true,
                illustration: "step-card-map"
            ),
            StepCardModel(
                stepNumber: 3,
                totalSteps: 3,
                stepIndicatorText: "Step 3/3",
                description: "Make your first investment and start building your property portfolio.",
                actionButtonText: "Start Investing",
                isActionEnabled: false,
                tipText: "Complete verification first",
                illustration: "step-card-map-with-comments"
            )
        ]
    }
    
    private var onboardingActions: [StepCardAction?] {
        [
            StepCardAction { print("Create Account tapped") },
            StepCardAction { print("Verify Identity tapped") },
            nil // No action for disabled step
        ]
    }
}

// MARK: - Preview
struct StepCardExample_Previews: PreviewProvider {
    static var previews: some View {
        StepCardExample()
    }
}
