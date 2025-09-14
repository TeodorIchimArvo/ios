//
//  StepCardCarousel.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI
import SwiftUITooltip

// MARK: - Step Card Carousel Component
public struct StepCardCarousel: View {
    @State private var currentIndex: Int = 0
    @State private var showTooltipForIndex: Int? = nil
    
    private let models: [StepCardModel]
    private let actions: [StepCardAction?]

    private var tooltipConfig = DefaultTooltipConfig()

    public init(
        models: [StepCardModel],
        actions: [StepCardAction?] = []
    ) {
        self.models = models
        self.actions = actions.isEmpty ? Array(repeating: nil, count: models.count) : actions

        tooltipConfig.backgroundColor = .white
        tooltipConfig.shadowColor = .gray
        tooltipConfig.shadowRadius = 0.5
        tooltipConfig.borderColor = .gray
        tooltipConfig.borderWidth = 0.5
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Single card with swipeable content inside
            ZStack {
                VStack(alignment: .leading, spacing: 12) {
                // Step indicator
                HStack {
                    Text(currentModel.stepIndicatorText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(.darkGray))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(.filterLightGray))
                        .cornerRadius(12)
                    
                    Spacer()
                }
                
                // Swipeable content area
                TabView(selection: $currentIndex) {
                    ForEach(0..<models.count, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 16) {
                            // Description
                            Text(models[index].description)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundStyle(Color(.darkGray))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            // Button and image in HStack
                            HStack {
                                // Action button with tooltip
                                PrimaryButton(
                                    title: models[index].actionButtonText,
                                    style: .secondary,
                                    state: models[index].isActionEnabled ? .normal : .disabled,
                                    action: {
                                        actions[safe: index]??.onActionTapped()
                                    },
                                    disabledAction: {
                                        // Show tooltip when tapping disabled button
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            showTooltipForIndex = showTooltipForIndex == index ? nil : index
                                        }
                                    }
                                )
                                .tooltip(
                                  showTooltipForIndex == index,
                                  side: .top,
                                  config: tooltipConfig,
                                  content: {
                                    Text(models[index].tipText ?? "")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(.darkGray))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                })
                                
                                Spacer()
                                
                                // Illustration - right-bottom aligned
                                Image(models[index].illustration, bundle: Bundle.module)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(maxWidth: 100, maxHeight: 90)
                            }
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: 190)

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
                                width: geometry.size.width * CGFloat(currentModel.stepNumber) / CGFloat(currentModel.totalSteps),
                                height: 4
                            )
                            .animation(.easeInOut(duration: 0.6), value: currentIndex)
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
                                        value: currentIndex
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
    
    private var currentModel: StepCardModel {
        models[currentIndex]
    }
}

// MARK: - Array Extension for Safe Access
private extension Array {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Preview
struct StepCardCarousel_Previews: PreviewProvider {
    static var previews: some View {
        let models = [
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
        
        let actions = [
            StepCardAction { print("View Timeline tapped") },
            StepCardAction { print("Track Here tapped") },
            StepCardAction { print("Open WhatsApp Chat tapped") },
            nil // No action for disabled step
        ]
        
        StepCardCarousel(
            models: models,
            actions: actions
        )
        .padding()
        .background(Color(.secondaryGray))
        .previewLayout(.sizeThatFits)
    }
}
