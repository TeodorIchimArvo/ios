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
                .font(.blinkerBold(size: 24))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
            
            // Sub-headline
            Text("Explore properties and start building your portfolio")
                .font(.blinker(size: 16))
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
                    .font(.blinker(size: 18))
                    .foregroundColor(.black)

                CurrencyText.bold(value: viewModel.portfolioValue, size: 40, color: .black)
            }
            
            // Principal Invested
            HStack {
                Spacer()

                Text("Principal Invested")
                    .font(.blinker(size: 17))
                    .foregroundColor(.black)

                HStack(alignment: .bottom, spacing: 4) {
                    CurrencyText.semiBold(value: viewModel.principalInvested, size: 17, color: .black)

                    Text("+\(Int(viewModel.principalGrowthPercentage))%")
                        .font(.blinkerSemiBold(size: 14))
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
                            .font(.blinkerSemiBold(size: 20))
                            .foregroundColor(isPrimary ? .white : .buttonDarkGray)
                    }
                }
                
                Text(title)
                    .font(.blinkerSemiBold(size: 12))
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
                .font(.blinkerBold(size: 18))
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
                .font(.blinker(size: 14))
                .foregroundColor(.buttonDarkGray)
            
            Spacer()
            
            Text(value)
                .font(.blinkerSemiBold(size: 16))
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
                .font(.blinkerBold(size: 18))
                .foregroundColor(.buttonDarkGray)
            
            HStack {
                HStack(alignment: .center, spacing: 8) {
                    Image.arvoLogo
                        .resizable()
                        .frame(width: 20, height: 20)
                    
                    Text("\(viewModel.bricksPoints)")
                        .font(.blinkerBold(size: 24))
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
        VStack(alignment: .leading, spacing: 12) {
            // Header row - outside the card
            HStack {
                Text("Your Investments")
                    .font(.blinkerBold(size: 20))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button(action: {
                    // Navigate to charts
                    showChart = true
                }) {
                    HStack(spacing: 4) {
                        Text("View Charts")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundColor(.buttonDarkGray)
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.buttonDarkGray)
                    }
                }
            }
            
            // Stats card
            HStack(spacing: 0) {
                // Properties
                VStack(alignment: .leading, spacing: 4) {
                    Text("Properties")
                        .font(.blinker(size: 14))
                        .foregroundColor(.buttonDarkGray)
                    
                    Text("\(viewModel.propertiesCount)")
                        .font(.blinkerBold(size: 18))
                        .foregroundColor(.black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Occupancy Rate
                VStack(alignment: .leading, spacing: 4) {
                    Text("Occupancy Rate")
                        .font(.blinker(size: 14))
                        .foregroundColor(.buttonDarkGray)
                    
                    Text("\(Int(viewModel.occupancyRate))%")
                        .font(.blinkerBold(size: 18))
                        .foregroundColor(.black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Annual Investment Limit
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("Annual Invest. Limit")
                            .font(.blinker(size: 14))
                            .foregroundColor(.buttonDarkGray)
                    }
                    
                    HStack(spacing: 4) {
                        CurrencyText.bold(value: viewModel.annualInvestmentLimit, size: 18, color: .black)
                        
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            .background(Color.backgroundLightGray)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Investments List
    private var investmentsList: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.investments) { investment in
                investmentCard(investment)
            }
        }
    }
    
    private func investmentCard(_ investment: PortfolioInvestment) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Property Image with Leaf Icon Overlay
            ZStack(alignment: .topLeading) {
                // Property Image
                Group {
                    if let imageURL = investment.imageURL,
                       let url = URL(string: imageURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                    )
                            @unknown default:
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                            }
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.2))
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                // Leaf Icon Overlay
                LeafIcon(
                    iconName: investment.investmentStrategy.iconName,
                    color: investment.investmentStrategy.color,
                    imageOffset: CGPoint(x: -4, y: -2)
                )
            }
            
            // Investment Details
            VStack(alignment: .leading, spacing: 8) {
                // Status Tag
                HStack(spacing: 6) {
                    Image(systemName: investment.status.iconName)
                        .font(.system(size: 12))
                        .foregroundColor(investment.status.foregroundColor)
                    
                    Text(investment.status.rawValue)
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundColor(investment.status.foregroundColor)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(investment.status.backgroundColor)
                .cornerRadius(16)
                
                // Property Title
                Text(investment.description)
                    .font(.blinkerBold(size: 16))
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Investment Amount Row
                HStack(spacing: 4) {
                    Text("Investment Amount")
                        .font(.blinker(size: 14))
                        .foregroundColor(.buttonDarkGray)
                    
                    Spacer()
                    
                    CurrencyText.bold(value: investment.investmentAmount, size: 16, color: .black)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardOutline.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    PortfolioView(path: .constant([]), generalSelectedTab: .constant(.portfolio))
}
