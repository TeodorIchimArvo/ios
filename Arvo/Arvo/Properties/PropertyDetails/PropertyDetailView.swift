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

// MARK: - PropertyDetailView

struct PropertyDetailView: View {

    @StateObject private var viewModel: PropertyDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @Binding var generalSelectedTab: AppTab
    @State private var isBottomSheetExpanded: Bool = false
    @State private var isDocumentsExpanded: Bool = false

    // Price section visibility — drives floating overlay show/hide
    @State private var isPriceSectionVisible: Bool = true

    // Calculator state
    @State private var showCalculator: Bool = false
    @State private var showCalculatorChart: Bool = false
    @State private var initialInvestment: Double = 2000
    @State private var annualPropertyValueGrowth: Double = 10.0
    @State private var netRentalReturn: Double = 5.0
    @State private var projectedTotalReturn: Double = 0.0
    @State private var chartData: [InvestmentData] = []

    // Cart state
    @StateObject private var cartManager = CartManager.shared

    @State private var selectedStrategyTab = 0
    let propertyCard: PropertyCardModel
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
        guard UUID(uuidString: propertyCard.id.uuidString) != nil else {
            fatalError("Invalid property ID format in PropertyDetailView init")
        }
        self.propertyCard = propertyCard
        self.sharedMapView = sharedMapView
        self.onNavigateToProperty = onNavigateToProperty
        self.onNavigateToCart = onNavigateToCart
        self._generalSelectedTab = generalSelectedTab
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
                        detailsCard
                            .padding(.bottom, 100)
                    }
                }
                .background(alignment: .top) {
                    PropertyDetailImageCarouselView(
                        images: viewModel.property?.images ?? [],
                        selectedImageIndex: Binding(
                            get: { viewModel.selectedImageIndex },
                            set: { viewModel.selectedImageIndex = $0 }
                        )
                    )
                    .frame(height: 375)
                    .offset(y: -30)
                    .ignoresSafeArea(edges: .top)
                }
                .overlay(alignment: .top) {
                    PropertyDetailTopBarView(
                        cartItemCount: cartManager.itemCount,
                        onBack: { dismiss() },
                        onShare: { viewModel.shareProperty() },
                        onFavorite: { viewModel.toggleFavorite() },
                        onCart: { onNavigateToCart?() }
                    )
                    .padding(.top, 10)
                    .padding(.horizontal, 16)
                    .zIndex(10)
                }
                .safeAreaInset(edge: .bottom) {
                    if !isPriceSectionVisible && !isFundedClosed {
                        PropertyDetailCalculatorOverlayView(
                            propertyName: viewModel.property?.name ?? "",
                            property: viewModel.property,
                            propertyCard: propertyCard,
                            initialInvestment: $initialInvestment,
                            cartManager: cartManager,
                            onOpenCalculator: {
                                calculateInvestmentReturns()
                                showCalculator = true
                            }
                        )
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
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
            PropertyDetailMapPopupView(
                propertyCard: propertyCard,
                sharedMapView: sharedMapView,
                onClose: { viewModel.showMapPopup = false },
                onNavigateToProperty: { newProperty in
                    viewModel.showMapPopup = false
                    onNavigateToProperty?(newProperty)
                }
            )
        }
        .popup(
            isPresented: $showCalculator,
            blurIntensity: .standard,
            dismissOnTapOutside: true,
            onDismiss: {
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
                    calculateInvestmentReturns()
                    showCalculatorChart = true
                },
                onDismiss: {
                    showCalculator = false
                }
            )
            .padding(.horizontal, 24)
            .onAppear {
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
            if viewModel.property == nil && !viewModel.isLoading {
                viewModel.loadProperty(from: propertyCard)
            }
            ViewedPropertiesManager.shared.markAsViewed(propertyId: propertyCard.id)
            if viewModel.property != nil {
                initializeCalculatorFromProperty()
            }
            if chartData.isEmpty || projectedTotalReturn == 0 {
                calculateInvestmentReturns()
            }
        }
        .onChange(of: viewModel.property?.fundingStatus.isFunded) { _, isFunded in
            guard isFunded == true,
                  viewModel.investmentData == nil && !viewModel.isLoadingInvestment else { return }
            Task {
                await viewModel.loadInvestmentData()
            }
        }
    }

    // MARK: - Details Card

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(viewModel.property?.name ?? "")
                .font(.blinkerSemiBold(size: 24))
                .foregroundStyle(Color.black)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
                .multilineTextAlignment(.leading)

            VStack(alignment: .leading, spacing: 12) {
                PropertyDetailSummarySection(property: viewModel.property)

                PropertyDetailDistanceMapSection(
                    property: viewModel.property,
                    onViewMap: { viewModel.showMapPopup = true }
                )

                PropertyDetailPriceSection(
                    property: viewModel.property,
                    investmentData: viewModel.investmentData,
                    isLoadingInvestment: viewModel.isLoadingInvestment,
                    isFundedClosed: isFundedClosed,
                    fundingProgress: fundingProgress,
                    investors: viewModel.investors,
                    initialInvestment: $initialInvestment,
                    onOpenCalculator: {
                        calculateInvestmentReturns()
                        showCalculator = true
                    },
                    onAddToCart: addToCart,
                    onGoToPortfolio: { generalSelectedTab = .portfolio }
                )
                .onGeometryChange(for: Bool.self) { proxy in
                    let maxY = proxy.frame(in: .global).maxY
                    let screenHeight = UIScreen.main.bounds.height
                    let sheetTopFraction: CGFloat = isBottomSheetExpanded ? 0.1 : 0.3
                    let contentTopThreshold = screenHeight * sheetTopFraction + 60
                    return maxY > contentTopThreshold
                } action: { isVisible in
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isPriceSectionVisible = isVisible
                    }
                }

                PropertyDetailHighlightsSection(property: viewModel.property)
                
                PropertyDetailWhatInvestorsShouldExpectSection()

                PropertyDetailExitStrategySection(
                    exitYears: viewModel.property?.exitStrategy.years ?? 5
                )

                PropertyDetailFundingTimelineSection(timelineItems: timelineItems)

                PropertyDetailInvestmentStrategySection(
                    selectedTab: $selectedStrategyTab,
                    property: viewModel.property
                )

                PropertyDetailOverviewSection(
                    selectedTab: selectedStrategyTab,
                    property: viewModel.property,
                    propertyCard: propertyCard,
                    onViewMap: { viewModel.showMapPopup = true },
                    initialInvestment: $initialInvestment,
                    annualPropertyValueGrowth: $annualPropertyValueGrowth,
                    netRentalReturn: $netRentalReturn,
                    projectedTotalReturn: projectedTotalReturn,
                    onViewChart: {
                        calculateInvestmentReturns()
                        showCalculatorChart = true
                    },
                    onCalculateReturns: {
                        calculateInvestmentReturns()
                    }
                )

                Color.clear
                    .frame(height: 40)
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Helpers

    private var isFundedClosed: Bool {
        viewModel.property?.fundingStatus.isFunded ?? false
    }

    private var fundingProgress: Double {
        guard let fundingStatus = viewModel.property?.fundingStatus else { return 0.0 }
        return min(fundingStatus.percentageFunded / 100.0, 1.0)
    }

    private var timelineItems: [TimelineItem] {
        guard let property = viewModel.property else { return [] }
        return property.timeline.map { item in
            let status: TimelineStatus
            switch item.status {
            case .completed: status = .done
            case .inProgress: status = .inProgress
            case .upcoming: status = .upcoming
            }
            return TimelineItem(title: item.title, date: item.date, status: status)
        }
    }

    // MARK: - Cart Helpers

    private func addToCart() {
        guard let property = viewModel.property else { return }
        let imageURL = property.images.first
        let imageName = propertyCard.imageURLs.first ?? propertyCard.imageNames.first
        cartManager.addItem(
            propertyId: property.id,
            propertyName: property.name,
            propertyImageURL: imageURL,
            propertyImageName: imageName,
            investmentAmount: initialInvestment,
            annualYield: property.annualGrossYield,
            investmentStrategy: propertyCard.investmentStrategy
        )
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
            let appreciation = initialInvestment * pow(growthMultiplier, Double(i + 1)) - initialInvestment
            let value = initialInvestment + rentalIncome + appreciation
            totalReturn = value
            chartItems.append(InvestmentData(year: year, invested: initialInvestment, projected: value))
        }

        projectedTotalReturn = totalReturn
        chartData = chartItems
    }

    private func initializeCalculatorFromProperty() {
        guard let property = viewModel.property else { return }
        if initialInvestment == 2000 {
            initialInvestment = property.price
        }
        if netRentalReturn == 5.0 {
            netRentalReturn = property.annualGrossYield
        }
        calculateInvestmentReturns()
    }

    private var formattedInitialInvestment: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: initialInvestment)) ?? "AED \(Int(initialInvestment))"
    }

    private var formattedGrowth: String {
        "\(Int(annualPropertyValueGrowth)) %"
    }

    private var formattedRentalReturn: String {
        String(format: "%.1f %%", netRentalReturn)
    }

    private var formattedProjectedReturn: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: projectedTotalReturn)) ?? "AED \(Int(projectedTotalReturn))"
    }
}

// MARK: - Preview

#if DEBUG
struct PropertyDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let _ = MapTilerConfig.configure()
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
                )!
            )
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
