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

    // Price section visibility — drives floating overlay show/hide
    @State private var isPriceSectionVisible: Bool = true

    // Calculator state
    @State private var showCalculator: Bool = false
    @State private var initialInvestment: Double = 2000
    @State private var holdingPeriod: Double = 3
    @State private var annualPropertyValueGrowth: Double = 10.0
    @State private var netRentalReturn: Double = 5.0
    @State private var rentalReturnAmount: Double = 0.0
    @State private var valueGrowthAmount: Double = 0.0
    @State private var totalReturnAmount: Double = 0.0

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
                        notificationCount: 0,
                        onBack: { dismiss() },
                        onShare: { viewModel.shareProperty() },
                        onFavorite: { viewModel.toggleFavorite() },
                        onNotification: { /* TODO: Navigate to notifications */ },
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
        .sheet(isPresented: $showCalculator) {
            InvestmentCalculatorView(
                titleText: "Calculator",
                initialInvestmentTitleText: "Initial Investment",
                holdingPeriodTitleText: "Holding Period",
                holdingPeriodMinLabel: "1 year",
                holdingPeriodMaxLabel: "5 years",
                holdingPeriodSuffix: "years",
                rentalReturnTitleText: "Net Rental Return (%)",
                rentalReturnValueText: formattedRentalReturnAmount,
                valueGrowthTitleText: "Value Growth (%)",
                valueGrowthValueText: formattedValueGrowthAmount,
                totalReturnTitleText: "Total Return",
                totalReturnValueText: formattedTotalReturn,
                disclaimerText: "Above figures are approximates and not guaranteed",
                initialInvestmentValue: $initialInvestment,
                holdingPeriodValue: $holdingPeriod,
                netRentalReturnPercent: $netRentalReturn,
                valueGrowthPercent: $annualPropertyValueGrowth,
                onInvestmentChanged: { _ in calculateInvestmentReturns() },
                onHoldingPeriodChanged: { _ in calculateInvestmentReturns() },
                onNetRentalReturnChanged: { _ in calculateInvestmentReturns() },
                onValueGrowthChanged: { _ in calculateInvestmentReturns() }
            )
            .presentationDetents([.height(520)])
            .presentationDragIndicator(.hidden)
            .presentationBackground(Color.uiBackground)
            .onAppear {
                calculateInvestmentReturns()
            }
        }
        .onAppear {
            if viewModel.property == nil && !viewModel.isLoading {
                viewModel.loadProperty(from: propertyCard)
            }
            ViewedPropertiesManager.shared.markAsViewed(propertyId: propertyCard.id)
            if viewModel.property != nil {
                initializeCalculatorFromProperty()
            }
            if totalReturnAmount == 0 {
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

                PropertyDetailHighlightsSection(
                    property: viewModel.property,
                    timeline: viewModel.property?.timeline ?? []
                )

                if isFundedClosed {
                    fundedDisclaimerNote
                }

                PropertyDetailFundingTimelineSection(events: timelineEvents)

                PropertyDetailInvestmentStrategySection(
                    selectedTab: $selectedStrategyTab,
                    property: viewModel.property,
                    onCalculateInvestment: {
                        calculateInvestmentReturns()
                        showCalculator = true
                    }
                )
                
                PropertyDetailDocumentsSection(
                    documents: viewModel.property?.documents ?? []
                )

                PropertyDetailContactSection()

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

    private var fundedDisclaimerNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image.noticeCircled
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)

            Text("All information on this page is from the date that the property closed funding.")
                .font(.blinker(size: 14))
                .foregroundStyle(Color.sand5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.sand8, lineWidth: 1)
        )
    }

    private var timelineEvents: [PropertyDetailFundingTimelineSection.Event] {
        guard let property = viewModel.property else { return [] }
        let fundedDate = property.fundedDate
        return property.timeline.enumerated().map { index, item in
            let status: TimelineStatus
            switch item.status {
            case .completed: status = .done
            case .inProgress: status = .inProgress
            case .upcoming: status = .upcoming
            }
            return PropertyDetailFundingTimelineSection.Event(
                title: item.title,
                date: item.date,
                status: status,
                dateLabel: weeksAfterFundingLabel(
                    for: item.date,
                    fundedDate: fundedDate,
                    fallbackIndex: index
                ),
                info: Self.timelineInfoCopy[item.title.lowercased()]
            )
        }
    }

    private static let timelineInfoCopy: [String: InfoDrawerContent] = [
        "establishing an spv": InfoDrawerContent(
            title: "Establishing an SPV",
            body: "A Special Purpose Vehicle (SPV) is a dedicated legal entity created to hold the title deed for this property. Each property has its own SPV, ensuring your investment is ring-fenced from other assets."
        ),
        "title deed transfer and share issuance": InfoDrawerContent(
            title: "Title Deed Transfer and Share Issuance",
            body: "Once the funding target is reached, the property's title deed is transferred to the SPV through the Dubai Land Department. Shares in the SPV are then issued to investors in proportion to their investment."
        ),
        "first rental payment": InfoDrawerContent(
            title: "First Rental Payment",
            body: "The property is tenanted and rental income begins flowing to the SPV. Net rental income is distributed to investors after deducting running costs such as service charges, administration and property management costs."
        ),
    ]

    private func weeksAfterFundingLabel(
        for itemDate: Date,
        fundedDate: Date?,
        fallbackIndex: Int
    ) -> String {
        if let fundedDate {
            let days = Calendar.current.dateComponents(
                [.day],
                from: fundedDate,
                to: itemDate
            ).day ?? 0
            let weeks = max(1, Int((Double(days) / 7.0).rounded()))
            return "\(weeks) \(weeks == 1 ? "Week" : "Weeks") after Funding"
        }
        let weeks = fallbackIndex + 3
        return "\(weeks) Weeks after Funding"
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
        let years = Int(holdingPeriod)
        let annualRental = initialInvestment * (netRentalReturn / 100.0)
        let growthMultiplier = 1.0 + (annualPropertyValueGrowth / 100.0)

        rentalReturnAmount = annualRental * Double(years)
        valueGrowthAmount = initialInvestment * (pow(growthMultiplier, Double(years)) - 1.0)
        totalReturnAmount = rentalReturnAmount + valueGrowthAmount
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

    private var formattedRentalReturnAmount: String {
        formatDecimal(rentalReturnAmount)
    }

    private var formattedValueGrowthAmount: String {
        formatDecimal(valueGrowthAmount)
    }

    private var formattedTotalReturn: String {
        formatDecimal(totalReturnAmount)
    }

    private func formatDecimal(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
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
