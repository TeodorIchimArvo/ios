//
//  PortfolioView.swift
//  Arvo
//
//  Created by Konrad on 11.11.2025.
//

import DesignSystem
import SwiftUI
import MapTilerSDK

struct PortfolioView: View {
    @Binding var path: [PortfolioNavigation]
    @Binding var generalSelectedTab: AppTab
    @StateObject private var viewModel = PortfolioViewModel()
    @StateObject private var mapViewModel = MapTilerViewModel()
    @State private var showCalculator = false
    @State private var showChart = false
    @State private var isBottomSheetExpanded: Bool = true // Default to expanded

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Background Map View
                mapBackgroundView
                
                // More button on top of map
                VStack {
                    HStack {
                        Spacer()
                        
                        CircledButton(type: .more) {
                            // Handle menu
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 1.0)
                                .onEnded { _ in
                                    // Load mocked portfolio data on long press
                                    viewModel.loadSampleData()
                                }
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }
                    
                    Spacer()
                }
                
                // Bottom Sheet with Portfolio Content - positioned 80px from top
                GeometryReader { geometry in
                    if viewModel.hasInvestments {
                        ScrollableBottomSheet(
                            isExpanded: $isBottomSheetExpanded,
                            collapsedHeight: 138,
                            expandedHeight: geometry.size.height * 1.1,
                            includeTabBarHeight: true // Extend over tab bar
                        ) {
                            VStack(spacing: 0) {
                                portfolioContentInSheet
                            }
                            .padding(.horizontal, 16)
                        }
                        .offset(y: 80) // Position 80px from top
                    } else {
                        ScrollableBottomSheet(
                            isExpanded: $isBottomSheetExpanded,
                            collapsedHeight: 138,
                            expandedHeight: geometry.size.height * 1.1,
                            includeTabBarHeight: true, // Extend over tab bar
                            background: {
                                portfolioEmptyStateBackground
                            }
                        ) {
                            VStack(spacing: 0) {
                                emptyStateInSheet
                            }
                            .padding(.horizontal, 16)
                        }
                        .offset(y: 80) // Position 80px from top
                    }
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: PortfolioNavigation.self) { destination in
                switch destination {
                case .calculator:
                    EmptyView()
                case .chart:
                    EmptyView()
                }
            }
            .sheet(isPresented: $showCalculator) {
                PortfolioCalculatorSheet(
                    viewModel: viewModel,
                    showCalculator: $showCalculator,
                    showChart: $showChart
                )
            }
            .sheet(isPresented: $showChart) {
                PortfolioChartSheet(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadPortfolio()
            }
        }
    }
    
    // MARK: - Background Map View
    private var mapBackgroundView: some View {
        // Use MTMapViewContainer directly (same as PropertiesView but without navigation dependency)
        MTMapViewContainer(
            map: mapViewModel.mapView,
            onMapReady: nil,
            onMapInitialized: {
                // Map is ready
                mapViewModel.loadProperties()
            },
            onMarkerTapped: { coordinate in
                // Handle marker tap if needed
            }
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all, edges: .top)
    }
    
    // MARK: - Empty State Background
    private var portfolioEmptyStateBackground: some View {
        GeometryReader { geometry in
            ZStack {
                // Unblurred image
                Image(designSystem: "portfolio-empty-bg")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .background(Color.white)

                // Blurred image with gradient mask
                Image(designSystem: "portfolio-empty-bg")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .blur(radius: 24)
                    .clipped()
                    .mask(
                        // Progressive blur gradient mask
                        // Start: (0%, 35.4%) with blur 24
                        // End: (38.91%, 64.67%) with blur 0
                        LinearGradient(
                            stops: [
                                .init(color: .white.opacity(1.0), location: 0.0),  // Full blur at start
                                .init(color: .white.opacity(0.0), location: 1.0)   // No blur at end
                            ],
                            startPoint: UnitPoint(
                                x: 0.0,  // X start: 0%
                                y: 0.354 // Y start: 35.4%
                            ),
                            endPoint: UnitPoint(
                                x: 0.3891, // X end: 38.91%
                                y: 0.6467  // Y end: 64.67%
                            )
                        )
                    )
            }
        }
    }
    
    // MARK: - Empty State in Sheet
    private var emptyStateInSheet: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Headline
            Text("Start growing your wealth today")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
            
            // Sub-headline
            Text("Explore properties and start building your portfolio")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
            
            // CTA Button
            PrimaryButton(
                title: "Go to Properties",
                style: .primary,
                widthMode: .fitContent,
                action: {
                    generalSelectedTab = .properties
                }
            )
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 80)
    }
    
    // MARK: - Portfolio Content in Sheet
    private var portfolioContentInSheet: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Portfolio Value Card
                portfolioValueCard
                    .padding(.top, 24)
                
                // Action Buttons
                actionButtonsView
                    .padding(.top, 24)
                
                // Expected Annual Return Section
                expectedReturnSection
                    .padding(.top, 24)
                
                // Bricks Points Section
                bricksPointsSection
                    .padding(.top, 24)
                
                // Your Investments Summary
                investmentsSummarySection
                    .padding(.top, 24)
                
                // Investment Listings
                investmentsList
                    .padding(.top, 16)
                
                Spacer(minLength: 100) // Space for tab bar
            }
        }
    }
    
    // MARK: - Portfolio Value Card
    private var portfolioValueCard: some View {
        VStack(alignment: .center, spacing: 16) {
            // Portfolio Value
            VStack(alignment: .center, spacing: 8) {
                Text("Portfolio Value")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.black)

                CurrencyText.bold(value: viewModel.portfolioValue, size: 40, color: .black)
            }
            
            // Principal Invested
            HStack {
                Spacer()

                Text("Principal Invested")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(.black)

                HStack(alignment: .bottom, spacing: 4) {
                    CurrencyText.semiBold(value: viewModel.principalInvested, size: 17, color: .black)

                    Text("+\(Int(viewModel.principalGrowthPercentage))%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.tabGreen)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.backgroundLightGray)
                        .cornerRadius(4)
                }

                Spacer()
            }
        }
        .multilineTextAlignment(.center)
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Action Buttons
    private var actionButtonsView: some View {
        HStack(spacing: 16) {
            actionButton(
                title: "Invest",
                iconName: "refresh",
                isPrimary: true,
                useDesignSystemIcon: true,
                showBorder: true
            ) {
                generalSelectedTab = .properties
            }
            
            actionButton(
                title: "Deposit",
                iconName: "plus",
                isPrimary: true
            ) {
                // Handle deposit
            }
            
            actionButton(
                title: "Calculate",
                iconName: "calculator",
                isPrimary: false,
                useDesignSystemIcon: true,
                showBorder: true
            ) {
                showCalculator = true
            }

            actionButton(
                title: "View Map",
                iconName: "location-pin",
                isPrimary: false,
                useDesignSystemIcon: true,
                showBorder: true
            ) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    isBottomSheetExpanded = false
                }
            }
        }
    }
    
    private func actionButton(
        title: String,
        iconName: String,
        isPrimary: Bool,
        useDesignSystemIcon: Bool = false,
        showBorder: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isPrimary ? Color.primaryOrange : Color.secondaryGray)
                        .frame(width: 48, height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: showBorder ? 1 : 0)
                        )
                    
                    if useDesignSystemIcon {
                        Image(designSystem: iconName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundColor(isPrimary ? .white : .buttonDarkGray)
                    } else {
                        Image(systemName: iconName)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(isPrimary ? .white : .buttonDarkGray)
                    }
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.buttonDarkGray)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Expected Return Section
    private var expectedReturnSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Expected Annual Return")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)

            VStack(spacing: 12) {
                metricRow(
                    label: "Expected Annual Return",
                    value: "\(String(format: "%.2f", viewModel.expectedAnnualReturn))%"
                )
                
                metricRow(
                    label: "Monthly Rent Received",
                    value: formatCurrency(viewModel.monthlyRentReceived)
                )
                
                metricRow(
                    label: "Total Rent Received",
                    value: formatCurrency(viewModel.totalRentReceived)
                )
                
                metricRow(
                    label: "Total Value Growth",
                    value: formatCurrency(viewModel.totalValueGrowth)
                )
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.buttonDarkGray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.buttonDarkGray)
        }
    }
    
    private func formatCurrency(_ value: Double, useAED: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return useAED ? "AED \(formatted)" : "Đ \(formatted)"
    }
    
    // MARK: - Bricks Points Section
    private var bricksPointsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Bricks Points")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            
            HStack {
                HStack(alignment: .center, spacing: 8) {
                    Image.arvoLogo
                        .resizable()
                        .frame(width: 20, height: 20)
                    
                    Text("\(viewModel.bricksPoints)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.buttonDarkGray)
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    PrimaryButton(
                        title: "Earn More",
                        style: .secondary,
                        iconName: "chart.line.uptrend.xyaxis",
                        fontSize: 14,
                        borderMode: .rounded,
                        action: {
                            // Handle earn more
                        }
                    )
                    
                    PrimaryButton(
                        title: "Spend Points",
                        style: .secondary,
                        iconName: "gift",
                        fontSize: 14,
                        borderMode: .rounded,
                        action: {
                            // Handle spend points
                        }
                    )
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Investments Summary Section
    private var investmentsSummarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Your Investments")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
                
                Spacer()
                
                Button(action: {
                    // Navigate to charts
                    showChart = true
                }) {
                    HStack(spacing: 4) {
                        Text("View Charts")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#4C4744"))
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.buttonDarkGray)
                    }
                }
            }
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Properties")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.buttonDarkGray)
                    
                    Text("\(viewModel.propertiesCount)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.buttonDarkGray)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Occupancy Rate")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.buttonDarkGray)
                    
                    Text("\(Int(viewModel.occupancyRate))%")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.buttonDarkGray)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("Annual Invest. Limit")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                        
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    
                    CurrencyText.semiBold(value: viewModel.annualInvestmentLimit, size: 18, color: .buttonDarkGray)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Investments List
    private var investmentsList: some View {
        VStack(spacing: 16) {
            ForEach(viewModel.investments) { investment in
                investmentCard(investment)
            }
        }
    }
    
    private func investmentCard(_ investment: PortfolioInvestment) -> some View {
        HStack(spacing: 12) {
            // Property Image Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 80, height: 80)
            
            // Investment Details
            VStack(alignment: .leading, spacing: 8) {
                // Status Tag
                HStack {
                    Image(systemName: investment.status.iconName)
                        .font(.system(size: 10))
                        .foregroundColor(investment.status.color)
                    
                    Text(investment.status.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(investment.status.color)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(investment.status.color.opacity(0.1))
                .cornerRadius(4)
                
                // Description
                Text(investment.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black)
                    .lineLimit(2)
                
                // Investment Amount
                HStack {
                    Text("Investment Amount:")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                    
                    CurrencyText.semiBold(value: investment.investmentAmount, size: 14, color: .buttonDarkGray)
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}

#Preview {
    PortfolioView(path: .constant([]), generalSelectedTab: .constant(.portfolio))
}
