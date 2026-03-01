//
//  InvestmentDetailView.swift
//  Arvo
//
//  Created by Konrad on 17.01.2026.
//

import SwiftUI
import DesignSystem

struct InvestmentDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var generalSelectedTab: AppTab
    let investment: PortfolioInvestment

    @State private var selectedImageIndex = 0
    @State private var isBottomSheetExpanded: Bool = false

    // Mock data - would come from API
    private let propertyImages = [
        "https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800",
        "https://images.unsplash.com/photo-1518684079-3c830dcef090?w=800",
        "https://images.unsplash.com/photo-1582672060674-bc2bd808a8b5?w=800"
    ]

    private let initialPropertyValue: Double = 708209
    private let currentPropertyValue: Double = 732000
    private let valueGrowthPercentage: Double = 2.94

    private let investmentAmount: Double = 125000
    private let totalAmount: Double = 500000
    private let sharePercentage: Double = 25
    private let estNetRentalReturn: Double = 6.44

    private let rentEarned: Double = 3060
    private let totalAnnualRentEarned: Double = 5400
    private let rentSharePercentage: Double = 56.7
    private let lastPaymentDate = "Oct 12, 2025"
    private let lastPaymentAmount: Double = 120.43
    private let nextPaymentDate = "Nov 12, 2025"
    private let nextPaymentAmount: Double = 120.43

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                imageCarousel
                    .frame(height: geo.size.height * 0.45 + geo.safeAreaInsets.top)
                    .clipped()

                ScrollableBottomSheet(
                    isExpanded: $isBottomSheetExpanded,
                    collapsedHeight: 0.7,
                    expandedHeight: 0.9,
                    backgroundColor: .uiBackground,
                    includeTabBarHeight: true
                ) {
                    contentCard
                        .padding(.bottom, 140)
                }
                .padding(.top, geo.safeAreaInsets.top)
            }
            .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .top) {
            topNavigationBar
                .padding(.top, 10)
                .padding(.horizontal, 16)
                .zIndex(10)
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Top Navigation Bar
    private var topNavigationBar: some View {
        HStack {
            // Back button
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }

            Spacer()

            // More button
            Button {
                // Handle more options
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
        }
    }

    // MARK: - Image Carousel
    private var imageCarousel: some View {
        ZStack(alignment: .bottomLeading) {
            TabView(selection: $selectedImageIndex) {
                ForEach(0..<propertyImages.count, id: \.self) { index in
                    AsyncImage(url: URL(string: propertyImages[index])) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                        @unknown default:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                        }
                    }
                    .clipped()
                    .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))

            // Strategy icon overlay at bottom-left
            strategyIcon
                .padding(.bottom, 60)
                .padding(.leading, 16)
        }
        .clipped()
    }

    // MARK: - Strategy Icon
    private var strategyIcon: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 36, height: 36)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)

            Image(systemName: "leaf.fill")
                .font(.system(size: 16))
                .foregroundColor(.secondaryGreen2)
        }
    }

    // MARK: - Content Card
    private var contentCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Status badges
            statusBadges
                .padding(.top, 8)

            // Property Title
            Text(investment.description)
                .font(.blinkerSemiBold(size: 20))
                .foregroundColor(.textVeryDarkGray)
                .multilineTextAlignment(.leading)

            // Property details
            propertyDetails

            // Withdraw Investment button (countdown)
            withdrawInvestmentButton

            // Go to Property button
            goToPropertyButton

            // Property Value Card
            propertyValueCard

            // Live Updates
            liveUpdatesSection

            // Investment Amount Card
            investmentAmountCard

            // Rent Earned Card
            rentEarnedCard

            // Documents Section
            documentsSection

            Spacer(minLength: 40)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Status Badges
    private var statusBadges: some View {
        HStack(spacing: 8) {
            // Funding badge
            HStack(spacing: 4) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 12))
                Text("Funding")
                    .font(.blinkerSemiBold(size: 12))
            }
            .foregroundColor(.secondaryGreen2)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.secondaryGreen4)
            .cornerRadius(8)

            // Status badge
            HStack(spacing: 4) {
                Image(systemName: investment.status.iconName)
                    .font(.system(size: 12))
                Text(investment.status.rawValue)
                    .font(.blinkerSemiBold(size: 12))
            }
            .foregroundColor(investment.status.foregroundColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(investment.status.backgroundColor)
            .cornerRadius(8)
        }
    }

    // MARK: - Property Details
    private var propertyDetails: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "bed.double.fill")
                    .font(.system(size: 12))
                Text("1 Bed")
                    .font(.blinker(size: 14))
            }
            .foregroundColor(.textDarkBrownGray)

            Text("|")
                .foregroundColor(.textDarkBrownGray)

            HStack(spacing: 4) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 12))
                Text("Stat #2")
                    .font(.blinker(size: 14))
            }
            .foregroundColor(.textDarkBrownGray)

            Text("|")
                .foregroundColor(.textDarkBrownGray)

            Text("Downtown")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrownGray)
        }
    }

    // MARK: - Withdraw Investment Button
    private var withdrawInvestmentButton: some View {
        Button {
            // Handle withdraw investment
        } label: {
            HStack(spacing: 8) {
                Text("Withdraw Investment")
                    .font(.blinkerSemiBold(size: 16))
                Text("47:59:12")
                    .font(.blinkerSemiBold(size: 16))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(Color.primaryOrange)
            .cornerRadius(12)
        }
    }

    // MARK: - Go to Property Button
    private var goToPropertyButton: some View {
        Button {
            generalSelectedTab = .properties
            dismiss()
        } label: {
            HStack {
                Text("Go to Property")
                    .font(.blinkerSemiBold(size: 16))
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.textVeryDarkGray)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
    }

    // MARK: - Property Value Card
    private var propertyValueCard: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Initial Property Value")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)

                CurrencyText.semiBold(value: initialPropertyValue, size: 18, color: .textVeryDarkGray)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Text("Current Property Value")
                        .font(.blinker(size: 16))
                        .foregroundColor(.textDarkBrownGray)

                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 12))
                        .foregroundColor(.textDarkBrownGray)
                }

                HStack(spacing: 8) {
                    CurrencyText.semiBold(value: currentPropertyValue, size: 18, color: .textVeryDarkGray)

                    Text("+\(String(format: "%.2f", valueGrowthPercentage))%")
                        .font(.blinkerSemiBold(size: 12))
                        .foregroundColor(.secondaryGreen2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.secondaryGreen4)
                        .cornerRadius(4)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.sand8, lineWidth: 1)
        )
    }

    // MARK: - Live Updates Section
    private var liveUpdatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Live Updates")
                    .font(.blinkerBold(size: 18))
                    .foregroundColor(.black)

                Image(systemName: "arrow.up.right.square")
                    .font(.system(size: 14))
                    .foregroundColor(.black)
            }

            // Update card
            VStack(alignment: .leading, spacing: 8) {
                Text("5 months ago")
                    .font(.blinker(size: 12))
                    .foregroundColor(.secondaryGreen2)

                Text("Your property is now transferred!")
                    .font(.blinkerBold(size: 16))
                    .foregroundColor(.black)

                Text("The property tranfer has been successfully completed! You can now view the Title Deed in the Documents section.")
                    .font(.blinker(size: 14))
                    .foregroundColor(.buttonDarkGray)

                // House illustrations
                HStack(spacing: 16) {
                    Spacer()
                    ForEach(0..<3, id: \.self) { _ in
                        Image(systemName: "house.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orange.opacity(0.3))
                    }
                    Spacer()
                }
                .padding(.top, 8)

                // Progress dots
                HStack(spacing: 4) {
                    Spacer()
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                            .frame(width: 8, height: 8)
                        if index < 2 {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 30, height: 1)
                        }
                    }
                    Spacer()
                }
            }
            .padding(16)
            .background(Color.secondaryGreen4.opacity(0.5))
            .cornerRadius(12)
        }
    }

    // MARK: - Investment Amount Card
    private var investmentAmountCard: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Text("Investment Amount")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                Spacer()
                CurrencyText.semiBold(value: investmentAmount, size: 18, color: .textVeryDarkGray)
            }

            Divider()

            metricRow(label: "Total Amount", value: formatCurrency(totalAmount))
            metricRow(label: "Share", value: "\(Int(sharePercentage))%")
            metricRow(label: "Est. Net Rental Return", value: "\(String(format: "%.2f", estNetRentalReturn))%")
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.sand8, lineWidth: 1)
        )
    }

    // MARK: - Rent Earned Card
    private var rentEarnedCard: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Text("Rent Earned")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                Spacer()
                CurrencyText.semiBold(value: rentEarned, size: 18, color: .textVeryDarkGray)
            }

            Divider()

            metricRow(label: "Total Annual Rent Earned", value: formatCurrency(totalAnnualRentEarned))
            metricRow(label: "Share", value: "\(String(format: "%.1f", rentSharePercentage))%")

            HStack {
                Text("Last Payment")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                Spacer()
                Text(lastPaymentDate)
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                CurrencyText.semiBold(value: lastPaymentAmount, size: 16, color: .textVeryDarkGray)
            }

            HStack {
                Text("Next Payment")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                Spacer()
                Text(nextPaymentDate)
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                CurrencyText.semiBold(value: nextPaymentAmount, size: 16, color: .textVeryDarkGray)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.sand8, lineWidth: 1)
        )
    }

    // MARK: - Documents Section
    private var documentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Documents")
                .font(.blinkerBold(size: 18))
                .foregroundColor(.black)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    documentCard(title: "Investment Memo")
                    documentCard(title: "Projections")
                    documentCard(title: "Valuation Report")
                }
            }
        }
    }

    private func documentCard(title: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundColor(.textVeryDarkGray)

            Image(systemName: "arrow.up.right.square")
                .font(.system(size: 16))
                .foregroundColor(.textDarkBrownGray)
        }
        .frame(width: 140)
        .padding(16)
        .background(Color.cardFillMedium)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.cardOutline, lineWidth: 1)
        )
    }

    // MARK: - Helper Views
    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.blinker(size: 16))
                .foregroundColor(.textDarkBrownGray)

            Spacer()

            Text(value)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(.textVeryDarkGray)
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        let formatted = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return "Đ \(formatted)"
    }
}

#Preview {
    NavigationStack {
        InvestmentDetailView(
            generalSelectedTab: .constant(.portfolio),
            investment: PortfolioInvestment(
                id: UUID(),
                status: .vacant,
                description: "1 Bed in Canal Front Residences 4, Dubai Water Canal",
                investmentAmount: 125000,
                imageURL: nil,
                investmentStrategy: .capitalAppreciation
            )
        )
    }
}
