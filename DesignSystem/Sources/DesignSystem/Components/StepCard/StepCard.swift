//
//  StepCard.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI
import SwiftUITooltip

// MARK: - Step Card Component
public struct StepCard: View {
    @State private var showTooltip: Bool = false
    
    private let model: StepCardModel
    private let action: StepCardAction?

    private var tooltipConfig = DefaultTooltipConfig()

    public init(
        model: StepCardModel,
        action: StepCardAction? = nil
    ) {
        self.model = model
        self.action = action

        tooltipConfig.backgroundColor = .white
        tooltipConfig.shadowColor = .gray
        tooltipConfig.shadowRadius = 0.5
        tooltipConfig.borderColor = .gray
        tooltipConfig.borderWidth = 0.5
    }
    
    public var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 12) {
            // Step indicator
            HStack {
                Text(model.stepIndicatorText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(.darkGray))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.filterLightGray))
                    .cornerRadius(12)
                
                Spacer()
            }
            
            // Description
            Text(model.description)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Color(.darkGray))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            
            // Button and image in HStack
            HStack {
                // Action button with tooltip
                PrimaryButton(
                    title: model.actionButtonText,
                    style: .secondary,
                    state: model.isActionEnabled ? .normal : .disabled,
                    action: {
                        action?.onActionTapped()
                    },
                    disabledAction: {
                        // Show tooltip when tapping disabled button
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showTooltip.toggle()
                        }
                    }
                )
                .tooltip(
                  showTooltip,
                  side: .top,
                  config: tooltipConfig,
                  content: {
                  Text(model.tipText ?? "")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(.darkGray))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white)
                })

                Spacer()
                
                // Illustration - right-bottom aligned
                Image(model.illustration, bundle: Bundle.module)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 100, maxHeight: 90)
            }
            
            // Progress bar with smooth animation
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.filterLightGray))
                        .frame(height: 4)
                    
                    // Progress fill with gradient and animation
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(.primaryOrange),
                                    Color(.primaryOrange).opacity(0.8),
                                    Color(.primaryOrange)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geometry.size.width * CGFloat(model.stepNumber) / CGFloat(model.totalSteps),
                            height: 4
                        )
                        .animation(.easeInOut(duration: 0.6), value: model.stepNumber)
                        .overlay(
                            // Shimmer effect
                            RoundedRectangle(cornerRadius: 2)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.clear,
                                            Color.white.opacity(0.3),
                                            Color.clear
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(height: 4)
                                .offset(x: -geometry.size.width)
                                .animation(
                                    Animation.linear(duration: 1.5)
                                        .repeatForever(autoreverses: false),
                                    value: model.stepNumber
                                )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
            .frame(height: 4)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Preview
struct StepCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            // Enabled step card
            StepCard(
                model: StepCardModel(
                    stepNumber: 2,
                    totalSteps: 4,
                    stepIndicatorText: "Step 2/4",
                    description: "Track your SPV's financials— including cash balance and rental collections— at any time. Total transparency guaranteed.",
                    actionButtonText: "Track Here",
                    isActionEnabled: true,
                    illustration: "step-card-growth"
                ),
                action: StepCardAction {
                    print("Track Here tapped")
                }
            )
            
            // Disabled step card with tip
            StepCard(
                model: StepCardModel(
                    stepNumber: 4,
                    totalSteps: 4,
                    stepIndicatorText: "Step 4/4",
                    description: "Collaborate with your partners to assess the market and property valuation before deciding on your exit strategy.",
                    actionButtonText: "Property Forum",
                    isActionEnabled: false,
                    tipText: "Available 1 Year\nafter property\nfunding",
                    illustration: "step-card-agreement"
                )
            )
        }
        .padding()
        .background(Color(.secondaryGray))
        .previewLayout(.sizeThatFits)
    }
}
