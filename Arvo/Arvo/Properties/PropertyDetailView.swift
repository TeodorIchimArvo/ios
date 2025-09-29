//
//  PropertyDetailView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import MapKit
import SwiftUI

struct PropertyDetailView: View {

    @StateObject private var viewModel: PropertyDetailViewModelMocked
    @Environment(\.dismiss) private var dismiss
    @Binding var generalSelectedTab: AppTab
    @State private var isBottomSheetExpanded: Bool = false
    let propertyCard: PropertyCardModel?
    

    init(propertyCard: PropertyCardModel, generalSelectedTab: Binding<AppTab>) {
        self.propertyCard = propertyCard
        self._generalSelectedTab = generalSelectedTab
        self._viewModel = StateObject(
            wrappedValue: PropertyDetailViewModelMocked(propertyId: propertyCard.id)
        )
    }

    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white)
            } else if let _ = viewModel.property {
                ScrollableBottomSheet(
                    isExpanded: $isBottomSheetExpanded,
                    collapsedHeight: 590,
                    expandedHeight: 1.0
                ) {
                    // Details card with rounded top - slightly overlapping image to show rounded corners
                    detailsCard
                        .background(Color.white)
                        .clipShape(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 24,
                                bottomLeadingRadius: 0,
                                bottomTrailingRadius: 0,
                                topTrailingRadius: 24
                            )
                        )
                        .offset(y: -16)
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
                        .padding(.horizontal, 20)
                        .zIndex(10)
                }
            } else {
                Text("Property not found")
                    .font(.headline)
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
        .onAppear {
            // If we have a property card, load from it
            if let propertyCard = propertyCard {
                viewModel.loadProperty(from: propertyCard)
            }
        }
    }

    // MARK: - Components

    private var propertyImageCarousel: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(selection: $viewModel.selectedImageIndex) {
                ForEach(0..<(viewModel.property?.images.count ?? 0), id: \.self) { index in
                    Image.testPropertyImage
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .ignoresSafeArea(edges: .all)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .all)

            Text("\(viewModel.selectedImageIndex + 1)/\(viewModel.property?.images.count ?? 0)")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.5))
                .cornerRadius(20)
                .padding(.trailing, 20)
                .padding(.bottom, 70)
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
                
                CircledButton(type: .cart, badgeCount: 9) {
                    // Handle cart action
                }
            }
        }
    }
    
    private var detailsCard: some View {
        VStack(spacing: 0) {
            // Property Title Overlay (over image)
            VStack(alignment: .leading, spacing: 0) {
                Text(viewModel.property?.name ?? "")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.darkGray)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 16)
            }
            
            // Main content
            VStack(spacing: 24) {
                // Property Summary Section
                propertySummarySection
                    .padding(.horizontal, 20)
                
                // Distance and Map Section
                distanceMapSection
                    .padding(.horizontal, 20)
                
                // Property Price Section
                propertyPriceSection
                    .padding(.horizontal, 20)
                
                // Funding Status Section
                fundingStatusSection
                    .padding(.horizontal, 20)
                
                // Investment Metrics Section
                investmentMetricsSection
                    .padding(.horizontal, 20)
                
                // Timeline Section
                timelineSection
                    .padding(.horizontal, 20)
                
                Divider()
                    .ignoresSafeArea(edges: .horizontal)
                // Property Highlights Section
                propertyHighlightsSection
                    .padding(.horizontal, 20)
            }
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.property?.name ?? "")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.darkGray)

            HStack(spacing: 0) {
                // Property type
                HStack(spacing: 4) {
                    Image(systemName: "building.2")
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)
                    Text(viewModel.property?.propertyType ?? "")
                }

                Text(" | ")
                    .foregroundStyle(Color.gray)

                // Status
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 14))
                    Text(viewModel.property?.status ?? "")
                }

                Text(" | ")
                    .foregroundStyle(Color.gray)

                // Size
                HStack(spacing: 4) {
                    Image(systemName: "ruler")
                        .font(.system(size: 14))
                    Text("\(Int(viewModel.property?.size ?? 0)) sq. ft.")
                }
            }
            .font(.system(size: 14))
            .foregroundStyle(Color.gray)

            // Location
            HStack(spacing: 4) {
                Image(systemName: "location.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                Text(viewModel.property?.location ?? "")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.darkGray)
            }
        }
    }

    private var distanceSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.property?.distanceFromLandmark ?? "")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.darkGray)

                Text("Away from \(viewModel.property?.landmark ?? "")")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
            }

            Spacer()

            Button(action: { viewModel.showMapPopup = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "location")
                        .font(.system(size: 14))
                    Text("View Map")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(Color.primaryOrange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.primaryOrange, lineWidth: 1)
                )
            }
        }
    }

    private var propertyPriceSection: some View {
        VStack(spacing: 20) {
            // Views counter
            HStack {
                Text("Property Price")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.darkGray)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "eye")
                        .font(.system(size: 12))
                    Text("\(viewModel.property?.viewsCount ?? 0) people viewed")
                        .font(.system(size: 12))
                }
                .foregroundStyle(Color.gray)
            }

            // Price
            HStack(alignment: .bottom) {
                Text(viewModel.property?.formattedPrice ?? "")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Color.darkGray)
                Spacer()
            }

            // Funding status
            if viewModel.property?.fundingStatus.isFunded ?? false {
                HStack {
                    Text("100% funded")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.darkGray)

                    Spacer()

                    if let fundedDate = viewModel.property?.fundedDate {
                        Text("Funded on \(fundedDate, formatter: dateFormatter)")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gray)

                        Image(systemName: "info.circle")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gray)
                    }
                }
            }

            // Investors info
            VStack(spacing: 16) {
                infoRow(
                    title: "Investors",
                    value:
                        "\(viewModel.property?.fundingStatus.totalInvestors ?? viewModel.property?.fundingStatus.currentInvestors ?? 0)"
                )

                infoRow(
                    title: "Average Investment",
                    value: formatCurrency(
                        viewModel.property?.averageInvestment ?? 0,
                        currency: viewModel.property?.currency ?? "$"))

                infoRow(
                    title: "Ann. Gross Yield",
                    value: "\(String(format: "%.2f", viewModel.property?.annualGrossYield ?? 0))%")

                infoRow(
                    title: "Est. Capital Appreciation",
                    value:
                        "\(String(format: "%.2f", viewModel.property?.estimatedCapitalAppreciation ?? 0))%"
                )

                infoRow(
                    title: "Current Valuation",
                    value: formatCurrency(
                        viewModel.property?.currentValuation ?? 0,
                        currency: viewModel.property?.currency ?? "$"
                    ))
            }
        }
    }

    private func investmentValueSection(portfolio: InvestorPortfolio) -> some View {
        VStack(spacing: 20) {
            HStack {
                Text("Your Investment Value")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.filterGreen)

                Spacer()

                Text(portfolio.formattedInvestmentValue)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.filterGreen)
            }
            .padding(16)
            .background(Color.filterGreen)
            .cornerRadius(12)

            // Portfolio details
            VStack(spacing: 16) {
                infoRow(title: "Rent Earned Total", value: portfolio.formattedRentEarnedTotal)

                infoRow(title: "Your Share", value: portfolio.formattedRentEarnedShare)

                infoRow(
                    title: "Total Property Appreciation",
                    value: portfolio.formattedTotalPropertyAppreciation)

                infoRow(title: "Your Share", value: portfolio.formattedAppreciationShare)
            }

            // Go to Portfolio button
            Button(action: {
                generalSelectedTab = .portfolio
            }) {
                Text("Go to Portfolio")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.primaryOrange)
                    .cornerRadius(12)
            }
        }
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Color.gray)

            Spacer()

            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.darkGray)
        }
    }

    private var propertySummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Property type, status, and size
            HStack(spacing: 0) {
                // Property type
                HStack(spacing: 4) {
                    Image(systemName: "bed.double")
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)
                    Text(viewModel.property?.propertyType ?? "")
                }

                Text(" | ")
                    .foregroundStyle(Color.gray)

                // Status
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 14))
                        .foregroundStyle(.green)
                    Text(viewModel.property?.status ?? "")
                }

                Text(" | ")
                    .foregroundStyle(Color.gray)

                // Size
                HStack(spacing: 4) {
                    Image(systemName: "square.grid.3x3")
                        .font(.system(size: 14))
                    Text("\(Int(viewModel.property?.size ?? 0)) sq. ft.")
                }
            }
            .font(.system(size: 14))
            .foregroundStyle(Color.gray)

            // Location
            HStack(spacing: 4) {
                Image(systemName: "location.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                Text(viewModel.property?.location ?? "")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.darkGray)
            }
        }
    }

    private var distanceMapSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.property?.distanceFromLandmark ?? "")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.darkGray)

                Text("Away from \(viewModel.property?.landmark ?? "")")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
            }

            Spacer()

            Button(action: { viewModel.showMapPopup = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "location")
                        .font(.system(size: 14))
                    Text("View Map")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(Color.primaryOrange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.primaryOrange, lineWidth: 1)
                )
            }
        }
    }

    private var fundingStatusSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if viewModel.property?.fundingStatus.isFunded ?? false {
                HStack {
                    Text("100% funded")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.darkGray)

                    Spacer()

                    if let fundedDate = viewModel.property?.fundedDate {
                        Text("Funded on \(fundedDate, formatter: dateFormatter)")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gray)

                        Image(systemName: "info.circle")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gray)
                    }
                }
            }
        }
    }
    
    private var investmentMetricsSection: some View {
        VStack(spacing: 16) {
            infoRow(
                title: "Investors",
                value: "\(viewModel.property?.fundingStatus.totalInvestors ?? viewModel.property?.fundingStatus.currentInvestors ?? 0)"
            )

            infoRow(
                title: "Average Investment",
                value: formatCurrency(
                    viewModel.property?.averageInvestment ?? 0,
                    currency: viewModel.property?.currency ?? "$"
                )
            )

            infoRow(
                title: "Est. Net Yield",
                value: "\(String(format: "%.2f", viewModel.property?.annualGrossYield ?? 0))%"
            )

            infoRow(
                title: "Est. Capital Appreciation",
                value: "\(String(format: "%.2f", viewModel.property?.estimatedCapitalAppreciation ?? 0))%"
            )

            infoRow(
                title: "Est. 5 Year Return",
                value: "48.51%"
            )
        }
    }
    
    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Timeline")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.darkGray)
            
            TimeLine(items: timelineItems)
        }
    }
    
    private var propertyHighlightsSection: some View {
        VStack(spacing: 16) {
            // Well priced card
            highlightCard(
                icon: .coupons,
                title: "Well priced",
                description: "This property offers a 10% discount compared to the building average"
            )
            
            // Current rent card
            highlightCard(
                icon: .coins,
                title: "Current rent is 6,900 AED/month",
                description: "Rent is distributed monthly to your wallet, after standard charges and fees"
            )
            
            // Annual gross yield card
            highlightCard(
                icon: .chartLine,
                title: "7.82% annual gross yield",
                description: "With a net yield of 5.33% and a price per square foot of AED 1,034"
            )
            .padding(.top, 20)
        }
    }
    
    private func highlightCard(icon: Image, title: String, description: String) -> some View {
        HStack(spacing: 12) {
            icon
                .font(.system(size: 16))
                .foregroundStyle(Color.primaryOrange)
                .frame(width: 20, height: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.darkGray)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
            }
            
            Spacer()
        }
        .padding(.horizontal, 0)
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

    private var mapPopupView: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Property Location")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.darkGray)

                Spacer()

                Button(action: { viewModel.showMapPopup = false }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.darkGray)
                        .frame(width: 32, height: 32)
                        .background(Color.gray)
                        .clipShape(Circle())
                }
            }
            .padding(20)

            // Map placeholder
            ZStack {
                Rectangle()
                    .fill(Color.gray)

                VStack(spacing: 16) {
                    Image(systemName: "map")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.gray)

                    Text("Map View")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.gray)
                }
            }
            .frame(height: 400)

            // Location info
            VStack(spacing: 12) {
                Text(viewModel.property?.name ?? "")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.darkGray)

                Text(
                    "\(viewModel.property?.distanceFromLandmark) from \(viewModel.property?.landmark)"
                )
                .font(.system(size: 14))
                .foregroundStyle(Color.gray)
            }
            .padding(20)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(radius: 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(20)
    }

    // MARK: - Helpers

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
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}


#Preview {
    NavigationView {
        PropertyDetailView(
            propertyCard: PropertyCardModel.mockedFirstProperty,
            generalSelectedTab: .constant(.properties)
        )
    }
}
