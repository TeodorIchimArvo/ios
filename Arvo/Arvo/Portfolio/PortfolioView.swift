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
    @Binding var propertiesPath: [PropertiesNavigation]
    @Binding var generalSelectedTab: AppTab
    @StateObject private var viewModel = PortfolioViewModel()
    @StateObject private var mapViewModel = MapTilerViewModel()
    @StateObject private var verificationManager = VerificationBannerManager.shared
    @State private var showCalculator = false
    @State private var showEarnMore = false
    @State private var isBottomSheetExpanded: Bool = true // Default to expanded
    @State private var withdrawSuccessAmount: Double? = nil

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
                                    // Load empty state on long press
                                    viewModel.loadEmptyState()
                                }
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                    }
                    
                    Spacer()
                }
                
                // Bottom Sheet with Portfolio Content - positioned 46px from top
                GeometryReader { geometry in
                    if !verificationManager.isKycApproved {
                        ScrollableBottomSheet(
                            isExpanded: $isBottomSheetExpanded,
                            collapsedHeight: 138,
                            expandedHeight: geometry.size.height * 1.1,
                            backgroundColor: Color(red: 244/255, green: 244/255, blue: 241/255), // #F4F4F1
                            includeTabBarHeight: true
                        ) {
                            notVerifiedContentInSheet
                                .padding(.horizontal, 16)
                        }
                        .offset(y: 46)
                    } else if viewModel.hasInvestments {
                        ScrollableBottomSheet(
                            isExpanded: $isBottomSheetExpanded,
                            collapsedHeight: 138,
                            expandedHeight: geometry.size.height * 1.1,
                            backgroundColor: Color(red: 244/255, green: 244/255, blue: 241/255), // #F4F4F1
                            includeTabBarHeight: true // Extend over tab bar
                        ) {
                            portfolioContentInSheet
                                .padding(.horizontal, 16)
                        }
                        .offset(y: 46) // Position 46px from top
                    } else {
                        ScrollableBottomSheet(
                            isExpanded: $isBottomSheetExpanded,
                            collapsedHeight: 138,
                            expandedHeight: geometry.size.height * 1.1,
                            backgroundColor: Color(red: 244/255, green: 244/255, blue: 241/255), // #F4F4F1
                            includeTabBarHeight: true
                        ) {
                            emptyContentInSheet
                                .padding(.horizontal, 16)
                        }
                        .offset(y: 46)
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
                case .pendingInvestmentDetail:
                    PendingInvestmentDetailView(generalSelectedTab: $generalSelectedTab)
                case .investmentDetail(let investment):
                    InvestmentDetailView(
                        generalSelectedTab: $generalSelectedTab,
                        propertiesPath: $propertiesPath,
                        investment: investment,
                        onWithdrew: { amount in
                            withdrawSuccessAmount = amount
                        }
                    )
                }
            }
            .sheet(isPresented: $showCalculator) {
                PortfolioCalculatorSheet(
                    viewModel: viewModel,
                    showCalculator: $showCalculator
                )
            }
            .sheet(isPresented: $showEarnMore) {
                EarnMoreSheet()
            }
            .onAppear {
                viewModel.loadPortfolio()
            }
            .task {
                await verificationManager.checkVerificationStatus()
            }
            .overlay(alignment: .bottom) {
                if let amount = withdrawSuccessAmount {
                    WithdrawSuccessToast(
                        amount: amount,
                        onGoToWallet: {
                            withdrawSuccessAmount = nil
                            generalSelectedTab = .wallet
                        },
                        onDismiss: { withdrawSuccessAmount = nil }
                    )
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: amount) {
                        try? await Task.sleep(nanoseconds: 4_000_000_000)
                        withAnimation(.easeInOut) { withdrawSuccessAmount = nil }
                    }
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: withdrawSuccessAmount)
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
    
    // MARK: - Empty Content in Sheet
    private var emptyContentInSheet: some View {
        VStack(spacing: 0) {
            portfolioValueCard
                .padding(.top, 12)

            bricksPointsSection
                .padding(.top, 12)

            emptyPrompt
                .padding(.top, 12)
                .padding(.bottom, 140)
        }
    }

    private var emptyPrompt: some View {
        portfolioPromptCard(
            title: "You don't have any investments yet",
            subtitle: nil,
            buttonTitle: "Make Your First Investment",
            isButtonPrimary: false
        ) {
            generalSelectedTab = .properties
        }
    }
    
    // MARK: - Not-Verified Content in Sheet
    private var notVerifiedContentInSheet: some View {
        VStack(spacing: 0) {
            portfolioValueCard
                .padding(.top, 12)

            bricksPointsSection
                .padding(.top, 12)

            notVerifiedPrompt
                .padding(.top, 12)
                .padding(.bottom, 140)
        }
    }

    private var notVerifiedPrompt: some View {
        portfolioPromptCard(
            title: "Looks like your Account is Not Verified yet",
            subtitle: "DFSA regulations require us to verify your identity and address before you are able to invest on Arvo",
            buttonTitle: "Get Verified",
            isButtonPrimary: true
        ) {
            OnboardingManager.shared.startOnboarding(flow: .verification)
        }
    }

    private func portfolioPromptCard(
        title: String,
        subtitle: String?,
        buttonTitle: String,
        isButtonPrimary: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.outline1.opacity(0.25))
                            .frame(width: 60, height: 10)
                        Spacer()
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.outline1.opacity(0.25))
                            .frame(width: 60, height: 10)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 32)

            VStack(spacing: 12) {
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .tracking(-0.16)
                    .foregroundColor(KYCColors.sand2)
                    .multilineTextAlignment(.center)

                if let subtitle {
                    Text(subtitle)
                        .font(.blinker(size: 14))
                        .tracking(-0.14)
                        .foregroundColor(KYCColors.sand4)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button(action: onTap) {
                    Text(buttonTitle)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(isButtonPrimary ? .white : KYCColors.sand2)
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(isButtonPrimary ? Color.primaryOrange : Color.white)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isButtonPrimary ? .clear : Color.outline1.opacity(0.4), lineWidth: 1)
                        }
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .padding(.horizontal, 24)

            Image(designSystem: "portfolio-empty-bg")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 120)
                .clipped()
                .mask(
                    LinearGradient(
                        colors: [.clear, .white.opacity(0.65), .white],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .padding(.top, 16)
        }
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Portfolio Content in Sheet
    private var portfolioContentInSheet: some View {
        VStack(spacing: 0) {
            // Portfolio Value Card with Action Buttons
            portfolioValueCard
                .padding(.top, 12)
            
            // Net Rental Return Section
            expectedReturnSection
                .padding(.top, 12)
            
            // Bricks Points Section
            bricksPointsSection
                .padding(.top, 12)
            
            // Your Investments Summary
            investmentsSummarySection
                .padding(.top, 12)
            
            // Investment Listings
            investmentsList
                .padding(.top, 16)
                .padding(.bottom, 140) // Space for tab bar
        }
    }
    
    // MARK: - Portfolio Value Card
    private var portfolioValueCard: some View {
        let labelMuted = Color(red: 130/255, green: 123/255, blue: 119/255) // #827b77
        let valueDark = Color(red: 76/255, green: 71/255, blue: 68/255)    // #4c4744
        let badgeBg = Color(red: 239/255, green: 239/255, blue: 239/255)    // #efefef
        let badgeText = Color(red: 95/255, green: 130/255, blue: 0/255)      // #5f8200
        return VStack(alignment: .center, spacing: 0) {
            // Portfolio Value
            VStack(alignment: .center, spacing: 4) {
                Text("Portfolio Value")
                    .font(.blinker(size: 16))
                    .foregroundColor(Color(red: 37/255, green: 35/255, blue: 34/255))
                
                CurrencyText.semiBold(value: viewModel.portfolioValue, size: 36, color: Color(red: 37/255, green: 35/255, blue: 34/255))
            }
            .padding(.top, 20)
            
            // Principal Invested
            HStack(spacing: 4) {
                Spacer()
                
                Text("Principal Invested")
                    .font(.blinker(size: 14))
                    .foregroundColor(labelMuted)
                
                HStack(spacing: 4) {
                    CurrencyText.semiBold(value: viewModel.principalInvested, size: 14, color: valueDark)
                    
                    Text("+\(Int(viewModel.principalGrowthPercentage))%")
                        .font(.blinkerSemiBold(size: 12))
                        .foregroundColor(badgeText)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(badgeBg)
                        .cornerRadius(4)
                }
                
                Spacer()
            }
            .padding(.top, 4)
            .padding(.bottom, 12)
            
            // Separator
            Rectangle()
                .fill(Color(red: 130/255, green: 123/255, blue: 119/255).opacity(0.25))
                .frame(height: 1)
                .padding(.horizontal, -24)
            
            // Action Buttons
            actionButtonsView
                .padding(.vertical, 18)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    // MARK: - Action Buttons
    private var actionButtonsView: some View {
        HStack(spacing: 8) {
            actionButton(
                title: "Invest",
                iconName: "refresh",
                isPrimary: true,
                useDesignSystemIcon: true
            ) {
                generalSelectedTab = .properties
            }
            
            Spacer()
            
            actionButton(
                title: "Deposit",
                iconName: "plus",
                isPrimary: true
            ) {
                // Handle deposit
            }
            .opacity(verificationManager.isKycApproved ? 1.0 : 0.5)
            .disabled(!verificationManager.isKycApproved)
            
            Spacer()

            actionButton(
                title: "Calculate",
                iconName: "calculator",
                isPrimary: false,
                useDesignSystemIcon: true,
                cornerRadius: 8
            ) {
                showCalculator = true
            }
            
            Spacer()

            actionButton(
                title: "View Map",
                iconName: "location-pin",
                isPrimary: false,
                useDesignSystemIcon: true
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
        cornerRadius: CGFloat = 8,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(isPrimary ? Color.primaryOrange : Color.secondaryGray)
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .stroke(isPrimary ? Color.clear : Color.outline1.opacity(0.4), lineWidth: 1)
                        )
                    
                    if useDesignSystemIcon {
                        Image(designSystem: iconName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundColor(isPrimary ? .white : .buttonDarkGray)
                    } else {
                        Image(systemName: iconName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(isPrimary ? .white : .buttonDarkGray)
                    }
                }
                
                Text(title)
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textVeryDarkGray)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Expected Net Rental Yield Section
    private var expectedReturnSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header with title and percentage on same row
            HStack {
                Text("Expected Net Rental Yield")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.black)
                
                Spacer()
                
                Text("\(String(format: "%.2f", viewModel.expectedAnnualReturn))%")
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(.black)
            }
            
            VStack(spacing: 8) {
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
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.blinker(size: 16))
                .foregroundColor(Color(red: 37/255, green: 35/255, blue: 34/255)) // #252322
            
            Spacer()
            
            Text(value)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color(red: 76/255, green: 71/255, blue: 68/255)) // #4c4744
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
        RewardsPointsSectionView(points: "\(viewModel.bricksPoints)") {
            showEarnMore = true
        }
    }
    
    // MARK: - Investments Summary Section
    private var investmentsSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header row - outside the card
            HStack {
                Text("Your Investments")
                    .font(.blinkerSemiBold(size: 20))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button(action: {
                    // Navigate to distribution charts
                    showEarnMore = true
                }) {
                    HStack(spacing: 2) {
                        Text("View Charts")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundColor(Color(red: 76/255, green: 71/255, blue: 68/255)) // #4c4744
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(Color(red: 76/255, green: 71/255, blue: 68/255))
                    }
                }
            }
            
            // Stats card
            let statsLabelColor = Color(red: 130/255, green: 123/255, blue: 119/255) // #827b77
            let statsValueColor = Color(red: 37/255, green: 35/255, blue: 34/255) // #252322
            HStack(spacing: 8) {
                // Properties
                VStack(alignment: .leading, spacing: 2) {
                    Text("Properties")
                        .font(.blinker(size: 14))
                        .foregroundColor(statsLabelColor)
                    
                    Text("\(viewModel.propertiesCount)")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(statsValueColor)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Occupancy Rate
                VStack(alignment: .leading, spacing: 2) {
                    Text("Occupancy Rate")
                        .font(.blinker(size: 14))
                        .foregroundColor(statsLabelColor)
                    
                    Text("\(Int(viewModel.occupancyRate))%")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(statsValueColor)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Annual Investment Limit
                VStack(alignment: .leading, spacing: 2) {
                    Text("Annual Invest. Limit")
                        .font(.blinker(size: 14))
                        .foregroundColor(statsLabelColor)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    
                    HStack(spacing: 2) {
                        CurrencyText(
                            value: Int(viewModel.annualInvestmentLimit),
                            font: .blinkerSemiBold(size: 16),
                            fontSize: 16,
                            color: statsValueColor,
                            iconPosition: .leading,
                            spacing: 0
                        )
                        
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 14))
                            .foregroundColor(statsLabelColor)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .background(Color(red: 251/255, green: 251/255, blue: 249/255)) // #fbfbf9
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(red: 130/255, green: 123/255, blue: 119/255).opacity(0.4), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Investments List
    private var investmentsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(viewModel.investments) { investment in
                if investment.status == .pendingBankTransfer {
                    NavigationLink(value: PortfolioNavigation.pendingInvestmentDetail) {
                        investmentCard(investment)
                    }
                    .buttonStyle(.plain)
                } else {
                    NavigationLink(value: PortfolioNavigation.investmentDetail(investment: investment)) {
                        investmentCard(investment)
                    }
                    .buttonStyle(.plain)
                }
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
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.2))
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .clipped()
                            case .failure:
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.2))
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                    )
                            @unknown default:
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.2))
                            }
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.2))
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    }
                }
                .frame(width: 72, height: 72)
                
                // Leaf Icon Overlay
                LeafIcon(
                    iconName: investment.investmentStrategy.iconName,
                    color: investment.investmentStrategy.color,
                    imageOffset: CGPoint(x: -4, y: -2)
                )
            }
            .cornerRadius(12)

            // Investment Details
            VStack(alignment: .leading, spacing: 8) {
                // Status Tag
                HStack(spacing: 2) {
                    Image(systemName: investment.status.iconName)
                        .font(.system(size: 12))
                        .foregroundColor(investment.status.foregroundColor)

                    Text(investment.status.rawValue)
                        .font(.blinkerSemiBold(size: 12))
                        .foregroundColor(investment.status.foregroundColor)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(investment.status.backgroundColor)
                .cornerRadius(8)

                // Property Title
                Text(investment.description)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(0)
                
                // Investment Amount Row
                HStack(spacing: 4) {
                    Text("Investment Amount")
                        .font(.blinker(size: 16))
                        .foregroundColor(.buttonDarkGray)
                    
                    Spacer()
                    
                    CurrencyText.semiBold(value: investment.investmentAmount, size: 16, color: .black)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardOutline.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    PortfolioView(
        path: .constant([]),
        propertiesPath: .constant([]),
        generalSelectedTab: .constant(.portfolio)
    )
}

struct RewardsPointsSectionView: View {
    let points: String
    let goToRewardsAction: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Earn Points. Build Your Portfolio")
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(.sand2)
                .shadow(color: .black.opacity(0.3), radius: 0.4, y: 0.2)
            
            HStack {
                earnPointsTag(designSystemIcon: "fi-investing", title: "Investing")
                Spacer()
                earnPointsTag(designSystemIcon: "fi-referral", title: "Refer Friends")
                Spacer()
                earnPointsTag(designSystemIcon: "fi-rewards", title: "Achievements")
            }
            
            HStack(alignment: .bottom, spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Points Balance")
                        .font(.blinker(size: 16))
                        .foregroundColor(KYCColors.sand4)
                    
                    HStack(spacing: 6) {
                        Image.arvoLogo
                            .resizable()
                            .frame(width: 19, height: 20)
                        
                        Text(points)
                            .font(.blinkerSemiBold(size: 24))
                            .foregroundColor(.sand2)
                    }
                }
                
                Spacer()
                
                Button(action: goToRewardsAction) {
                    HStack(spacing: 4) {
                        Text("Go To Rewards")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundColor(.textVeryDarkGray)
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.textVeryDarkGray)
                    }
                    .frame(height: 36)
                    .padding(.horizontal, 16)
                    .background(Color.cardFillMedium)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.cardOutline, lineWidth: 1)
                    )
                    .cornerRadius(12)
                }
            }
            .padding(.top, 8)
        }
        .padding(12)
        .background(
            Image.portfolioCardBackground
                .resizable()
                .scaledToFill()
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .inset(by: 0.5)
                .stroke(Color(red: 0.85, green: 0.85, blue: 0.85), lineWidth: 1)
        )
        .shadow(color: Color(hex: "#171717").opacity(0.04), radius: 0, x: 0, y: 0)
        .shadow(color: Color(hex: "#171717").opacity(0.04), radius: 0.5, x: 0, y: 1)
        .shadow(color: Color(hex: "#171717").opacity(0.04), radius: 1.5, x: 0, y: 3)
        .shadow(color: Color(hex: "#171717").opacity(0.04), radius: 3, x: 0, y: 6)
        .shadow(color: Color(hex: "#171717").opacity(0.04), radius: 5, x: 0, y: 10)
        .shadow(color: Color(hex: "#171717").opacity(0.04), radius: 10, x: 0, y: 20)
    }
    
    private func earnPointsTag(designSystemIcon: String? = nil, systemIcon: String? = nil, title: String) -> some View {
        HStack(spacing: 2) {
            if let dsIcon = designSystemIcon {
                Image(designSystem: dsIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(.sand2)
            } else if let sfIcon = systemIcon {
                Image(systemName: sfIcon)
                    .font(.system(size: 14))
                    .foregroundColor(.sand2)
                    .frame(width: 20, height: 20)
            }
            
            Text(title)
                .font(.blinker(size: 14))
                .foregroundColor(.sand2)
        }
    }
}
