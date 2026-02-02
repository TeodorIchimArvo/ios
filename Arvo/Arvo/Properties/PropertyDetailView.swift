//
//  PropertyDetailView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import CoreLocation
import DesignSystem
import MapTilerSDK
import SwiftUI

// MARK: - Remote Detail Image Component
struct RemoteDetailImage: View {
    let url: URL

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                // Loading state - show placeholder
                DetailImagePlaceholder()
            case .success(let image):
                // Success state - display image
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .drawingGroup()
            case .failure:
                // Error state - show placeholder
                DetailImagePlaceholder()
            @unknown default:
                DetailImagePlaceholder()
            }
        }
    }
}

// MARK: - Detail Image Placeholder
struct DetailImagePlaceholder: View {
    var body: some View {
        ZStack {
            Color.cardOutline.opacity(0.4)

            VStack(spacing: 12) {
                Image(systemName: "house.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(Color.secondaryGray)

                Text("Property Image")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.secondaryGray)
            }
        }
        .drawingGroup()
    }
}

struct PropertyDetailView: View {

    @StateObject private var viewModel: PropertyDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @Binding var generalSelectedTab: AppTab
    @State private var isBottomSheetExpanded: Bool = false
    @State private var isInvestorExpectExpanded: Bool = false
    @State private var isExitStrategyExpanded: Bool = false
    @State private var isDocumentsExpanded: Bool = false

    // Calculator state
    @State private var showCalculator: Bool = false
    @State private var showCalculatorChart: Bool = false
    @State private var initialInvestment: Double = 2000
    @State private var annualPropertyValueGrowth: Double = 10.0  // percentage
    @State private var netRentalReturn: Double = 5.0  // percentage
    @State private var projectedTotalReturn: Double = 0.0
    @State private var chartData: [InvestmentData] = []
    @FocusState private var isInvestmentFieldFocused: Bool

    // Cart state
    @StateObject private var cartManager = CartManager.shared

    @State private var selectedStrategyTab = 0
    let sampleTabs: [AdditionalInfoTabModel] = [
        AdditionalInfoTabModel(
            title: "Investment Strategy",
            selectedColor: .tabBlue,
            headerImageName: "infoCardChartPlus"
        ),
        AdditionalInfoTabModel(
            title: "Financials",
            selectedColor: .tabYellow,
            headerImageName: "infoCardDiamond"
        ),
        AdditionalInfoTabModel(
            title: "Next Steps",
            selectedColor: .tabGreen,
            headerImageName: "infoCardMap"
        ),
    ]
    let propertyCard: PropertyCardModel?
    let sharedMapView: MTMapView
    var onNavigateToProperty: ((PropertyCardModel) -> Void)?
    var onNavigateToCart: (() -> Void)?

    init(
        propertyCard: PropertyCardModel,
        sharedMapView: MTMapView,
        generalSelectedTab: Binding<AppTab>,
        onNavigateToProperty: ((PropertyCardModel) -> Void)? = nil,
        onNavigateToCart: (() -> Void)? = nil
    ) {
        // Verify ID is valid
        guard UUID(uuidString: propertyCard.id.uuidString) != nil else {
            fatalError("Invalid property ID format in PropertyDetailView init")
        }

        self.propertyCard = propertyCard
        self.sharedMapView = sharedMapView
        self.onNavigateToProperty = onNavigateToProperty
        self.onNavigateToCart = onNavigateToCart
        self._generalSelectedTab = generalSelectedTab
        // Don't load immediately in init - let onAppear handle it with the full propertyCard
        // This ensures we use loadProperty(from:) which has better error handling and logging
        self._viewModel = StateObject(
            wrappedValue: PropertyDetailViewModel(propertyId: nil)
        )
    }

    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white)
            } else if viewModel.property != nil {
                ScrollableBottomSheet(
                    isExpanded: $isBottomSheetExpanded,
                    collapsedHeight: 0.7,
                    expandedHeight: 0.9,
                    backgroundColor: .uiBackground,
                    includeTabBarHeight: true
                ) {
                    ZStack(alignment: .bottom) {
                        // Details card with rounded top
                        detailsCard
                            .padding(.bottom, 100)  // Space for bottom buttons
                    }
                }
                .background(alignment: .top) {
                    propertyImageCarousel
                        .frame(height: 375)
                        .offset(y: -30)
                        .ignoresSafeArea(edges: .top)
                }
                .overlay(alignment: .top) {
                    // Navigation overlay
                    topNavigationBar
                        .padding(.top, 10)
                        .padding(.horizontal, 16)
                        .zIndex(10)
                }
                .safeAreaInset(edge: .bottom) {
                    calculatorOverlayButton
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                }
            } else {
                Text("Property not found")
                    .font(.blinkerSemiBold(size: 17))
                    .foregroundStyle(Color.gray)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white)
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let property = viewModel.property {
                ShareSheet(items: ["Check out this property: \(property.name)"])
            }
        }
        .popup(isPresented: $viewModel.showMapPopup) {
            mapPopupView
        }
        .popup(
            isPresented: $showCalculator,
            blurIntensity: .standard,
            dismissOnTapOutside: true,
            onDismiss: {
                // If calculator is dismissed, also dismiss chart if it's open
                if showCalculatorChart {
                    showCalculatorChart = false
                }
            }
        ) {
            InvestmentCalculatorView(
                titleText: "Investment Calculator",
                initialInvestmentTitleText: "Initial Investment",
                propertyGrowthTitleText: "Annual Property Value Growth,",
                expectedAnnualYieldTitleText: "Net Rental Return",
                projectedReturnTitleText: "Projected Total Return of",
                projectedReturnText: formattedProjectedReturn,
                projectedReturnSuffixText: " in 5 years",
                viewChartButtonText: "View Chart",
                initialInvestmentValueText: formattedInitialInvestment,
                propertyGrowthValueText: formattedGrowth,
                expectedAnnualYieldValueText: formattedRentalReturn,
                onDecrementInitialInvestment: {
                    if initialInvestment > 0 {
                        initialInvestment = max(0, initialInvestment - 100)
                        calculateInvestmentReturns()
                    }
                },
                onIncrementInitialInvestment: {
                    initialInvestment += 100
                    calculateInvestmentReturns()
                },
                onDecrementGrowth: {
                    if annualPropertyValueGrowth > 0 {
                        annualPropertyValueGrowth = max(0, annualPropertyValueGrowth - 1)
                        calculateInvestmentReturns()
                    }
                },
                onIncrementGrowth: {
                    annualPropertyValueGrowth += 1
                    calculateInvestmentReturns()
                },
                onDecrementAnnualYield: {
                    if netRentalReturn > 0 {
                        netRentalReturn = max(0, netRentalReturn - 0.1)
                        calculateInvestmentReturns()
                    }
                },
                onIncrementAnnualYield: {
                    netRentalReturn += 0.1
                    calculateInvestmentReturns()
                },
                onViewChart: {
                    // Ensure calculation is up-to-date before opening chart
                    calculateInvestmentReturns()
                    // Open chart without closing calculator - chart will appear above calculator
                    showCalculatorChart = true
                },
                onDismiss: {
                    showCalculator = false
                    // Chart will be dismissed in popup's onDismiss callback above
                }
            )
            .padding(.horizontal, 24)
            .onAppear {
                // Ensure calculation runs when calculator view appears
                // This ensures chart data is ready even on first open
                calculateInvestmentReturns()
            }
        }
        .popup(
            isPresented: $showCalculatorChart,
            blurIntensity: .standard,
            dismissOnTapOutside: true,
            onDismiss: nil
        ) {
            InvestmentCalculatorChartView(
                titleText: "Investment Calculator",
                projectedReturnTitleText: "Projected Total Return of",
                projectedReturnText: formattedProjectedReturn,
                projectedReturnSuffixText: " in 5 years",
                closeButtonText: "Close Chart",
                xAxisTitle: "Year",
                yAxisTitle: "Amount",
                yAxisValueFormatter: { value in
                    let thousands = Int(value / 1000)
                    return "$\(thousands)K"
                },
                investments: chartData,
                onDismiss: {
                    showCalculatorChart = false
                }
            )
            .padding(.horizontal, 16)
        }
        .onAppear {
            // If we have a property card, load from it
            if let propertyCard = propertyCard {
                // Always use loadProperty(from:) to ensure we use the propertyCard's ID
                // This ensures consistency between list and annotation paths
                // Only load if not already loaded and not currently loading
                if viewModel.property == nil && !viewModel.isLoading {
                    viewModel.loadProperty(from: propertyCard)
                }
                // Mark property as viewed when detail view appears
                ViewedPropertiesManager.shared.markAsViewed(propertyId: propertyCard.id)
            }

            // Initialize calculator when property loads
            if viewModel.property != nil {
                initializeCalculatorFromProperty()
            }

            // Also ensure calculation runs even if property hasn't loaded yet
            // This handles the case where calculator is opened before property loads
            if chartData.isEmpty || projectedTotalReturn == 0 {
                calculateInvestmentReturns()
            }
            
            // Load investment data if property is funded_closed
            if let property = viewModel.property,
               property.status.lowercased().contains("funded_closed"),
               viewModel.investmentData == nil && !viewModel.isLoadingInvestment {
                Task {
                    await viewModel.loadInvestmentData()
                }
            }
        }
        .onChange(of: viewModel.property?.status) { _, newStatus in
            // Load investment data when property status changes to funded_closed
            if let status = newStatus,
               status.lowercased().contains("funded_closed"),
               viewModel.investmentData == nil && !viewModel.isLoadingInvestment {
                Task {
                    await viewModel.loadInvestmentData()
                }
            }
        }
    }

    // MARK: - Components

    private var propertyImageCarousel: some View {
        ZStack(alignment: .bottomTrailing) {
            // Get images from API or show placeholder if empty
            let images = viewModel.property?.images ?? []
            let imageCount = max(images.count, 1)

            TabView(
                selection: Binding(
                    get: { viewModel.selectedImageIndex },
                    set: { newValue in
                        // Ensure index stays within bounds
                        let maxIndex = max(imageCount - 1, 0)
                        viewModel.selectedImageIndex = min(max(newValue, 0), maxIndex)
                    }
                )
            ) {
                if images.isEmpty {
                    // Show placeholder when no images available
                    DetailImagePlaceholder()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .ignoresSafeArea(edges: .all)
                        .tag(0)
                } else {
                    // Show images from API
                    ForEach(0..<images.count, id: \.self) { index in
                        let imageURLString = images[index]
                        if !imageURLString.isEmpty, let url = URL(string: imageURLString) {
                            RemoteDetailImage(url: url)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .clipped()
                                .ignoresSafeArea(edges: .all)
                                .tag(index)
                        } else {
                            // Invalid URL - show placeholder
                            DetailImagePlaceholder()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .clipped()
                                .ignoresSafeArea(edges: .all)
                                .tag(index)
                        }
                    }
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .all)

            // Image counter - only show if there are multiple images
            if imageCount > 1 {
                Text("\(viewModel.selectedImageIndex + 1)/\(imageCount)")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(20)
                    .padding(.trailing, 20)
                    .padding(.bottom, 70)
            }
        }
    }

    private var topNavigationBar: some View {
        HStack {
            // Back button using design system CircledButton
            CircledButton(type: .back) {
                dismiss()
            }

            Spacer()

            // Action buttons using design system components
            HStack(spacing: 12) {
                CircledButton(type: .share) {
                    viewModel.shareProperty()
                }

                CircledButton(type: .star) {
                    viewModel.toggleFavorite()
                }

                CircledButton(type: .bell, badgeCount: 9) {
                    // Handle bell action
                }

                CircledButton(type: .cart, badgeCount: cartManager.itemCount) {
                    onNavigateToCart?()
                }
            }
        }
    }

    private var calculatorOverlayButton: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Property name/title
            Text(viewModel.property?.name ?? "")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.black)

            HStack(spacing: 12) {
                // Calculator button
                Button(action: {
                    calculateInvestmentReturns()  // Calculate initial values
                    showCalculator = true
                }) {
                    Image.calculator
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundStyle(Color.darkGray)
                        .frame(width: 44, height: 44)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                }

                // Price input field
                HStack(spacing: 4) {
                    Image.dirhamSign
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 16, height: 16)
                        .foregroundStyle(Color.darkGray)

                    TextField(
                        "",
                        text: Binding(
                            get: {
                                if isInvestmentFieldFocused {
                                    // Show raw number when editing (without currency symbol)
                                    return String(format: "%.0f", initialInvestment)
                                } else {
                                    // Show formatted number when not editing (currency symbol is separate)
                                    let formatter = NumberFormatter()
                                    formatter.numberStyle = .decimal
                                    formatter.maximumFractionDigits = 0
                                    return formatter.string(
                                        from: NSNumber(value: initialInvestment)) ?? ""
                                }
                            },
                            set: { newValue in
                                // Parse input and update initialInvestment
                                let numericString = newValue.filter { "0123456789".contains($0) }

                                if numericString.isEmpty {
                                    initialInvestment = 0
                                } else if let value = Double(numericString) {
                                    // Set reasonable bounds (0 to 100 million)
                                    initialInvestment = max(0, min(value, 100_000_000))
                                }

                                calculateInvestmentReturns()
                            }
                        )
                    )
                    .keyboardType(.numberPad)
                    .focused($isInvestmentFieldFocused)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.darkGray)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isInvestmentFieldFocused
                                ? Color.primaryOrange : Color.gray.opacity(0.3),
                            lineWidth: isInvestmentFieldFocused ? 2 : 1
                        )
                )
                .animation(.easeInOut(duration: 0.2), value: isInvestmentFieldFocused)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            isInvestmentFieldFocused = false
                        }
                    }
                }

                // Add button - adds property to cart
                Button(action: {
                    // Dismiss keyboard if focused
                    isInvestmentFieldFocused = false

                    // Add property to cart with current investment amount
                    guard let property = viewModel.property,
                        let propertyCard = propertyCard
                    else { return }

                    // Calculate annual income based on property's yield
                    let annualYield = property.annualGrossYield
                    let annualIncome = initialInvestment * (annualYield / 100.0)

                    // Calculate bricks points (1 point per 100 AED)
                    let bricksPoints = Int(initialInvestment / 100.0)

                    // Get first image URL or name
                    let imageURL = property.images.first
                    let imageName = propertyCard.imageURLs.first ?? propertyCard.imageNames.first

                    cartManager.addItem(
                        propertyId: property.id,
                        propertyName: property.name,
                        propertyImageURL: imageURL,
                        propertyImageName: imageName,
                        investmentAmount: initialInvestment,
                        annualYield: annualYield,
                        investmentStrategy: propertyCard.investmentStrategy
                    )
                }) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.primaryOrange)
                        .cornerRadius(8)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        .onTapGesture {
            // Dismiss keyboard when tapping outside the text field
            if isInvestmentFieldFocused {
                isInvestmentFieldFocused = false
            }
        }
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Property Title Overlay (over image)
            VStack(alignment: .leading, spacing: 0) {
                Text(viewModel.property?.name ?? "")
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundStyle(Color.black)
                    .padding(.horizontal, 16)
                    .padding(.top, 0)
                    .padding(.bottom, 12)
                    .multilineTextAlignment(.leading)
            }

            // Main content
            VStack(alignment: .leading, spacing: 12) {
                // Property Summary Section
                propertySummarySection

                // Distance and Map Section
                distanceMapSection

                // Property Price, Investment Metrics, and Timeline Combined Section
                propertyPriceMetricsTimelineSection

                // Property Highlights Section
                propertyHighlightsSection

                // What Investors Should Expect Section
                Text("What Investors Should Expect")
                    .font(.blinkerSemiBold(size: 16))
                    .frame(alignment: .leading)
                whatInvestorsShouldExpectSection

                // Exit Strategy Section
                exitStrategySection

                fundingTimelineSection

                investmentStrategySection

                // Documents Section
                documentsSection

                // Bottom spacing
                Color.clear
                    .frame(height: 40)
            }
            .padding(.horizontal, 16)
        }
    }

    private var propertySummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 4) {
                    Image.propertyType
                        .foregroundStyle(Color.darkGray)
                    Text(viewModel.property?.propertyType ?? "")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.darkGray)
                }

                Text(" | ")
                    .foregroundStyle(Color.gray)

                // Status
                HStack(spacing: 4) {
                    Image.propertyStatus
                        .foregroundStyle(Color.darkGray)
                    Text(viewModel.property?.status ?? "")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.darkGray)
                }

                Text(" | ")
                    .foregroundStyle(.gray)

                // Size
                HStack(spacing: 4) {
                    Image.squareMeter
                        .foregroundStyle(Color.darkGray)
                    Text("\(Int(viewModel.property?.size ?? 0)) sq. ft.")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.darkGray)
                }

                Text(" | ")
                    .foregroundStyle(.gray)
            }

            // Location
            HStack(spacing: 4) {
                Image.uaeFlag
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                Text(viewModel.property?.location ?? "")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.darkGray)
            }
        }
        .frame(alignment: .leading)
    }

    private var distanceMapSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.property?.distanceFromLandmark ?? "")
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundStyle(.black)

                Text("Away from \(viewModel.property?.landmark ?? "")")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.darkGray)
            }

            Spacer()
            ZStack(alignment: .trailing) {
                Image.mapPreviewButtonBackground
                    .resizable()
                    .scaledToFill()
                    .padding(.horizontal, -16)
                    .frame(alignment: .trailing)
                Button(action: { viewModel.showMapPopup = true }) {
                    HStack(spacing: 4) {
                        Image.locationPin
                            .font(.blinker(size: 14))
                            .foregroundStyle(Color.primaryOrange)
                        Text("View Map")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundStyle(.black)
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
                    )
                }
                .frame(alignment: .trailing)
            }
        }
        .frame(height: 58)
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
        )
    }

    private var propertyPriceMetricsTimelineSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header row with "Property Price" label and views counter
            HStack {
                Text("Property Price")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color(.darkGray))

                Spacer()

                HStack(spacing: 4) {
                    Image.sparkles
                        .font(.blinker(size: 12))
                    Text("\(viewModel.property?.viewsCount ?? 0) people viewed")
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.gray)
                }
            }

            // Price display with border
            CurrencyText.semiBold(
                value: viewModel.property?.price ?? 0,
                size: 30,
                color: .black
            )
            .multilineTextAlignment(.leading)
            .frame(alignment: .leading)

            // Funding Progress Bar
            VStack(alignment: .leading, spacing: 8) {
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)

                        // Progress fill - always show 100% for funded_closed, otherwise use fundingProgress
                        let progress = isFundedClosed ? 1.0 : fundingProgress
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.secondaryGreen2)
                            .frame(width: geometry.size.width * progress, height: 8)
                    }
                }
                .frame(height: 8)

                HStack {
                    // Funding status text - conditional based on investment data
                    if isFundedClosed, let investmentData = viewModel.investmentData {
                        if investmentData.hasInvestments, let amount = investmentData.userInvestmentAmount {
                            // User has investments - show their investment amount
                            Text("Your Investment: \(formatCurrency(amount, currency: "AED"))")
                                .font(.blinkerSemiBold(size: 14))
                                .foregroundStyle(Color.darkGray)
                        } else {
                            // User has no investments - show fully funded message
                            Text("Fully Funded - View Other Properties")
                                .font(.blinkerSemiBold(size: 14))
                                .foregroundStyle(Color.darkGray)
                        }
                    } else {
                        // Default funding percentage
                        Text("\(Int(fundingProgress * 100))% funded")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.darkGray)
                    }

                    Spacer()

                    if let fundedDate = viewModel.property?.fundedDate {
                        Text("Funded on \(fundedDate, formatter: dateFormatter)")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.darkGray)

                        Image(systemName: "info.circle")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.darkGray)
                    }
                }
            }

            // Investment Metrics
            // Show different metrics based on funded_closed status and investment data
            if isFundedClosed {
                if viewModel.isLoadingInvestment {
                    // Loading state
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding(.vertical, 20)
                        Spacer()
                    }
                } else if let investmentData = viewModel.investmentData {
                    // Show investment-specific metrics for funded_closed properties
                    VStack(spacing: 16) {
                        if investmentData.hasInvestments {
                            // User has investments - show user-specific data
                            #if os(iOS)
                            // Mobile: show rentEarnedTotal
                            if let rentEarnedTotal = investmentData.rentEarnedTotal {
                                infoRow(
                                    title: "Rent Earned Total",
                                    value: formatCurrency(rentEarnedTotal, currency: "AED")
                                )
                            }
                            #else
                            // Desktop: show netRentalReturn
                            if let netRentalReturn = investmentData.netRentalReturn {
                                infoRow(
                                    title: "Net Rental Return",
                                    value: "\(String(format: "%.2f", netRentalReturn))%"
                                )
                            }
                            #endif
                            
                            infoRow(
                                title: "Total Value Growth",
                                value: formatCurrency(investmentData.totalValueGrowth, currency: "AED")
                            )
                            
                            // User's share data
                            if let yourShare = investmentData.yourShare {
                                infoRow(
                                    title: "Your Rent Earned",
                                    value: formatCurrency(yourShare.rentEarned, currency: "AED")
                                )
                                
                                infoRow(
                                    title: "Your Value Growth",
                                    value: formatCurrency(yourShare.valueGrowth, currency: "AED")
                                )
                                
                                if let netReturn = yourShare.netRentalReturn {
                                    infoRow(
                                        title: "Your Net Return",
                                        value: "\(String(format: "%.2f", netReturn))%"
                                    )
                                }
                            }
                        } else {
                            // User has no investments - show property totals
                            infoRow(
                                title: "Total Rent Earned",
                                value: formatCurrency(investmentData.totalRentEarned, currency: "AED")
                            )
                            
                            infoRow(
                                title: "Total Value Growth",
                                value: formatCurrency(investmentData.totalValueGrowth, currency: "AED")
                            )
                        }
                    }
                }
                // If funded_closed but no data, section is hidden (no else branch)
            } else {
                // Default metrics for non-funded_closed properties
                VStack(spacing: 16) {
                    infoRow(
                        title: "Investors",
                        value:
                            "\(viewModel.property?.fundingStatus.totalInvestors ?? viewModel.property?.fundingStatus.currentInvestors ?? 0)"
                    )

                    HStack {
                        Text("Average Investment")
                            .font(.blinker(size: 14))
                            .foregroundStyle(Color.darkGray)

                        Spacer()

                        CurrencyText.semiBold(
                            value: viewModel.property?.averageInvestment ?? 0,
                            size: 14
                        )
                    }

                    infoRow(
                        title: "Est. Net Yield",
                        value: "\(String(format: "%.2f", viewModel.property?.annualGrossYield ?? 0))%"
                    )

                    infoRow(
                        title: "Est. Capital Appreciation",
                        value:
                            "\(String(format: "%.2f", viewModel.property?.estimatedCapitalAppreciation ?? 0))%"
                    )

                    infoRow(
                        title: "Est. 5 Year Return",
                        value: "48.51%"
                    )
                }
            }

            // Timeline
            VStack(alignment: .leading, spacing: 16) {
                Text("Timeline")
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundStyle(Color.darkGray)

                TimeLine(items: timelineItems)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
        )
    }

    private var propertyHighlightsSection: some View {
        VStack(spacing: 16) {
            // Well priced card - only show if discount data is available
            if let discount = pricingDiscount, discount > 0 {
                highlightCard(
                    icon: .coupons,
                    title: "Well priced",
                    description: "This property offers a \(String(format: "%.0f", discount))% discount compared to its valuation"
                )
            }

            // Current rent card - only show if monthly rent can be calculated
            if let calculatedMonthlyRent = monthlyRent, calculatedMonthlyRent > 0 {
                let formattedRent = formatCurrency(calculatedMonthlyRent, currency: "AED")
                highlightCard(
                    icon: .coins,
                    title: "Current rent is \(formattedRent) per month",
                    description:
                        "Rent is distributed monthly to your wallet, after standard charges and fees"
                )
            }

            // Net Rental Return card - only show if net yield data is available
            if let netYield = netRentalYield, netYield > 0 {
                let grossYield = grossRentalYield ?? 0.0
                highlightCard(
                    icon: .chartLine,
                    title: "\(String(format: "%.2f", netYield))% Net Rental Return",
                    description: grossYield > 0 
                        ? "With a Rental Return of \(String(format: "%.2f", grossYield))% without accounting for fees"
                        : "Net rental return after accounting for fees"
                )
            }

            // Informational card - always show, but use real funded date if available
            highlightCard(
                icon: .noticeCircled,
                title: "Informational",
                description: informationalDescription
            )
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
        )
    }
    
    // MARK: - Highlight Data Helpers
    
    /// Get informational description with funded date if available
    private var informationalDescription: String {
        if let fundedDate = viewModel.property?.fundedDate {
            return "All information on this page is from \(dateFormatter.string(from: fundedDate)), the date that the property closed funding."
        } else {
            return "All information on this page is from the date that the property closed funding."
        }
    }
    
    /// Calculate pricing discount percentage from property comparison data
    /// Returns nil if discount data is not available
    private var pricingDiscount: Double? {
        guard let property = viewModel.property else {
            return nil
        }
        
        // Try to calculate discount from price per sq ft comparison
        // If currentValuation and price are available, calculate discount
        if property.currentValuation > 0 && property.price > 0 {
            let discount = ((property.currentValuation - property.price) / property.currentValuation) * 100.0
            if discount > 0 {
                return discount
            }
        }
        
        // Note: PropertyDetailsAPI has propertyComparison.pricePerSqFt which could be used
        // but it's not currently mapped to PropertyDetailsModel
        // This would require adding the comparison data to the model
        
        return nil
    }
    
    /// Calculate monthly rent from annual rent or annual yield
    /// Returns nil if rent data is not available
    private var monthlyRent: Double? {
        guard let property = viewModel.property else {
            return nil
        }
        
        // Calculate from annual gross yield and price
        // Formula: monthlyRent = (price * annualGrossYield) / 100 / 12
        if property.annualGrossYield > 0 && property.price > 0 {
            let annualRent = (property.price * property.annualGrossYield) / 100.0
            let monthly = annualRent / 12.0
            if monthly > 0 {
                return monthly
            }
        }
        
        // Note: PropertyDetailsAPI.financials has annualGrossRent and annualRent fields
        // that could be used directly, but they're not currently mapped to PropertyDetailsModel
        // If needed, add annualGrossRent to PropertyDetailsModel and use: annualGrossRent / 12.0
        
        return nil
    }
    
    /// Get net rental yield percentage
    /// Returns nil if net yield data is not available
    private var netRentalYield: Double? {
        guard let property = viewModel.property else {
            return nil
        }
        
        // Use netRoi from keyMetrics if available
        if property.keyMetrics.netRoi > 0 {
            return property.keyMetrics.netRoi
        }
        
        // Fallback: use annualGrossYield as approximation
        // Note: This is simplified - actual net yield would account for fees and costs
        if property.annualGrossYield > 0 {
            return property.annualGrossYield
        }
        
        return nil
    }
    
    /// Get gross rental yield percentage
    /// Returns nil if gross yield data is not available
    private var grossRentalYield: Double? {
        guard let property = viewModel.property else {
            return nil
        }
        
        // Use rentalYield from keyMetrics if available
        if property.keyMetrics.rentalYield > 0 {
            return property.keyMetrics.rentalYield
        }
        
        // Fallback to annualGrossYield
        if property.annualGrossYield > 0 {
            return property.annualGrossYield
        }
        
        return nil
    }

    private var whatInvestorsShouldExpectSection: some View {
        StepCard(
            model: .init(
                stepNumber: 1,
                totalSteps: 3,
                stepIndicatorText: "Step 1/3",
                description:
                    "We will establish a Special Purpose Vehicle (SPV) in the DIFC and issue shares to all investors accordingly.",
                actionButtonText: "Next",
                illustration: "Test"
            ))
    }

    private var exitStrategySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            ExpandableCard(
                title: "Exit Strategy",
                isExpanded: $isExitStrategyExpanded
            ) {
                if let exitStrategy = viewModel.property?.exitStrategy {
                    VStack(alignment: .leading, spacing: 16) {
                        // Strategy overview
                        VStack(alignment: .leading, spacing: 8) {
                            Text(exitStrategy.strategy)
                                .font(.blinkerSemiBold(size: 16))
                                .foregroundStyle(Color.darkGray)

                            Text(exitStrategy.description)
                                .font(.blinker(size: 14))
                                .foregroundStyle(Color.gray)
                        }

                        // Exit details
                        VStack(spacing: 12) {
                            infoRow(
                                title: "Investment Period",
                                value: "\(exitStrategy.years) years"
                            )

                            infoRow(
                                title: "Target Return",
                                value: exitStrategy.formattedTargetReturn
                            )
                        }
                    }
                    .padding(16)
                    .background(Color.secondaryGray.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
        )
    }

    private var fundingTimelineSection: some View {
        // Timeline
        VStack(alignment: .leading, spacing: 16) {
            Text("Funding Timeline")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(.black)
            TimeLine(items: fundingTimeLineItems)
                .padding(16)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
                )
        }
    }

    private var investmentStrategySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            AdditionalInfoTabsView(
                tabs: sampleTabs,
                selectedIndex: $selectedStrategyTab
            ) {
                VStack(alignment: .leading, spacing: 12) {
                    switch selectedStrategyTab {
                    case 0:
                        Text("High Yield Properties")
                            .font(.headline)
                        Text(
                            "Properties designed to maximize rental income by offering higher-than-average rental yields."
                        )
                        .foregroundColor(.secondary)
                        Text("Prime Location")
                            .font(.headline)
                        Text(
                            "Sobha Hartland Greens is a residential complex made up of 6 residential mid-rise buildings and located along the Sobha Hartland Boulevard."
                        )
                        .foregroundColor(.secondary)
                    case 1:
                        HStack(spacing: 0) {
                            Text("Rental Yield")
                                .frame(alignment: .leading)
                            Spacer()
                            Text("5.5%")
                                .frame(alignment: .trailing)
                        }
                        HStack(spacing: 0) {
                            Text("Annual Costs")
                                .frame(alignment: .leading)
                            Spacer()
                            Text("1.5%")
                                .frame(alignment: .trailing)
                        }
                        HStack(spacing: 0) {
                            Text("Annual Net Yield")
                                .frame(alignment: .leading)
                            Spacer()
                            Text("4%")
                                .frame(alignment: .trailing)
                        }
                        Divider()
                        HStack(spacing: 0) {
                            Text("Projected Return")
                                .frame(alignment: .leading)
                                .fontWeight(.bold)
                            Spacer()
                            Text("42.5%")
                                .frame(alignment: .trailing)
                        }
                    case 2:
                        Text("1st Rental Payment")
                            .font(.headline)
                        HStack {
                            Text("Guaranteed")
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.2))
                                .cornerRadius(6)
                            Text("60 Days after Funding Closes")
                        }
                        .foregroundColor(.green)
                        Text("Receive Ownership Documents")
                            .font(.headline)
                        Text("Copy of the Title Deed")
                        Text("Share Certificate")
                    default:
                        EmptyView()
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16, corners: [.bottomLeft, .bottomRight, .topRight])
                .overlay(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 18,
                        bottomTrailingRadius: 18,
                        topTrailingRadius: 18
                    )
                    .stroke(Color.filterLightGray, lineWidth: 1)
                )
            }
            .padding(.vertical, 16)
            .background(Color(white: 0.96))
        }
    }

    private var documentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            ExpandableCard(
                title: "Property Documents",
                icon: Image(systemName: "doc.text"),
                isExpanded: $isDocumentsExpanded
            ) {
                VStack(spacing: 12) {
                    ForEach(viewModel.property?.documents ?? [], id: \.id) { document in
                        DocumentRow(
                            icon: documentIcon(for: document.type),
                            title: document.title,
                            subtitle: document.subtitle
                        ) {
                            // Handle document download/view
                            print("Viewing document: \(document.title)")
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Helper Views

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.darkGray)

            Spacer()

            Text(value)
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(.black)
        }
    }

    private func highlightCard(icon: Image, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            icon
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 30, height: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.blinkerBold(size: 16))
                    .foregroundStyle(Color.darkGray)

                Text(description)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(.horizontal, 0)
    }

    private func documentIcon(for type: PropertyDocument.DocumentType) -> Image {
        switch type {
        case .ownership:
            return Image(systemName: "doc.text.fill")
        case .valuation:
            return Image(systemName: "chart.bar.doc.horizontal.fill")
        case .inspection:
            return Image(systemName: "checkmark.seal.fill")
        case .legal:
            return Image(systemName: "scale.3d")
        case .financial:
            return Image(systemName: "dollarsign.circle.fill")
        }
    }

    private var timelineItems: [TimelineItem] {
        guard let property = viewModel.property else { return [] }

        return property.timeline.map { timelineItem in
            let status: TimelineStatus
            switch timelineItem.status {
            case .completed:
                status = .done
            case .inProgress:
                status = .inProgress
            case .upcoming:
                status = .upcoming
            }

            return TimelineItem(
                title: timelineItem.title,
                date: timelineItem.date,
                status: status
            )
        }
    }

    private var fundingTimeLineItems: [TimelineItem] {
        guard let property = viewModel.property else { return [] }

        return [
            .init(
                title: "Establishing an SPV",
                date: Date(timeIntervalSince1970: 1_713_148_800),
                status: .upcoming
            ),
            .init(
                title: "Title Deed Transfer and Share Issuance",
                date: Date(timeIntervalSince1970: 1_713_148_800),
                status: .upcoming
            ),
            .init(
                title: "First Rental Payment",
                date: Date(timeIntervalSince1970: 1_714_555_012),
                status: .upcoming
            ),
        ]
    }

    private var mapPopupView: some View {
        Group {
            if let propertyCard = propertyCard {
                PropertyDetailMapView(
                    propertyCard: propertyCard,
                    mapView: sharedMapView,
                    allProperties: [],  // Properties will be loaded by PropertyDetailMapView's ViewModel
                    onClose: {
                        viewModel.showMapPopup = false
                    },
                    onNavigateToProperty: { newProperty in
                        // Close the map popup first
                        viewModel.showMapPopup = false

                        // Navigate to the new property's detail view
                        onNavigateToProperty?(newProperty)
                    }
                )
                .background(Color.white)
                .cornerRadius(16)
                .shadow(radius: 20)
                .padding(20)
            } else {
                // Fallback if no property card
                VStack(spacing: 16) {
                    Image(systemName: "map")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.gray)

                    Text("Location not available")
                        .font(.blinker(size: 16))
                        .foregroundStyle(Color.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: 400)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(radius: 20)
                .padding(20)
            }
        }
    }

    // MARK: - Helpers
    
    /// Check if property status is funded_closed
    private var isFundedClosed: Bool {
        guard let status = viewModel.property?.status else { return false }
        return status.lowercased().contains("funded_closed")
    }

    /// Calculate funding progress as a value between 0.0 and 1.0
    private var fundingProgress: Double {
        guard let fundingStatus = viewModel.property?.fundingStatus else { return 0.0 }

        // percentageFunded is already a percentage (0-100), convert to 0.0-1.0
        return min(fundingStatus.percentageFunded / 100.0, 1.0)
    }

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    private func formatCurrency(_ value: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(currency) \(value)"
    }

    // MARK: - Calculator Helpers

    private func calculateInvestmentReturns() {
        let fixedYears = 5
        let annualRental = initialInvestment * (netRentalReturn / 100.0)
        let growthMultiplier = 1.0 + (annualPropertyValueGrowth / 100.0)

        var totalReturn = initialInvestment
        var chartItems: [InvestmentData] = []
        let currentYear = Calendar.current.component(.year, from: Date())

        for i in 0..<fixedYears {
            let year = currentYear + i
            let rentalIncome = annualRental * Double(i + 1)
            let appreciation =
                initialInvestment * pow(growthMultiplier, Double(i + 1)) - initialInvestment
            let value = initialInvestment + rentalIncome + appreciation

            totalReturn = value

            chartItems.append(
                InvestmentData(
                    year: year,
                    invested: initialInvestment,
                    projected: value
                ))
        }

        projectedTotalReturn = totalReturn
        chartData = chartItems
    }

    private func initializeCalculatorFromProperty() {
        guard let property = viewModel.property else { return }

        // Use property price as initial investment if not already set
        if initialInvestment == 2000 {  // Only if still at default
            initialInvestment = property.price
        }

        // Use property's annual gross yield if available
        if netRentalReturn == 5.0 {  // Only if still at default
            netRentalReturn = property.annualGrossYield
        }

        calculateInvestmentReturns()
    }

    private var formattedInitialInvestment: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: initialInvestment))
            ?? "AED \(Int(initialInvestment))"
    }

    private var formattedGrowth: String {
        return "\(Int(annualPropertyValueGrowth)) %"
    }

    private var formattedRentalReturn: String {
        return String(format: "%.1f %%", netRentalReturn)
    }

    private var formattedProjectedReturn: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: projectedTotalReturn))
            ?? "AED \(Int(projectedTotalReturn))"
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#if DEBUG
struct PropertyDetailView_Previews: PreviewProvider {
    static var previews: some View {
        // Configure MapTiler for preview
        let _ = MapTilerConfig.configure()

        // Create a mock map view for preview
        let mockMapView = MTMapView(
            frame: CGRect(x: 0, y: 0, width: 375, height: 400),
            options: MTMapOptions(
                center: CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744),
                zoom: 10.0
            ),
            referenceStyle: .custom(
                URL(
                    string:
                        "https://api.maptiler.com/maps/01997116-2e88-7000-9841-29e360371dbe/style.json?key=AcilJw4VawrGoLFti3DD"
                )!)
        )

        return NavigationView {
            PropertyDetailView(
                propertyCard: PropertyCardModel.mockedFirstProperty,
                sharedMapView: mockMapView,
                generalSelectedTab: .constant(.properties)
            )
        }
    }
}
#endif
