//
//  InvestmentDetailView.swift
//  Arvo
//
//  Created by Konrad on 17.01.2026.
//

import SwiftUI
import DesignSystem
import Networking

enum DocumentLanguage: String, CaseIterable, Identifiable {
    case english = "English"
    case arabic = "عربي"
    var id: String { rawValue }
}

struct InvestmentDocument: Identifiable, Hashable {
    let title: String
    var id: String { title }
}

struct InvestmentDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var generalSelectedTab: AppTab
    @Binding var propertiesPath: [PropertiesNavigation]
    let investment: PortfolioInvestment
    var onWithdrew: ((Double) -> Void)? = nil

    @State private var selectedImageIndex = 0
    @State private var isBottomSheetExpanded: Bool = false
    @State private var documentLanguage: DocumentLanguage = .english
    @State private var showWithdrawConfirmation: Bool = false
    @State private var withdrawCountdown: Int = 0
    @State private var isGoToPropertyLoading: Bool = false

    // Mock data — swap for API when portfolio endpoints exist.
    private let propertyImages = [
        "https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800",
        "https://images.unsplash.com/photo-1518684079-3c830dcef090?w=800",
        "https://images.unsplash.com/photo-1582672060674-bc2bd808a8b5?w=800"
    ]

    private let initialPropertyValue: Double = 708209
    private let currentPropertyValue: Double = 732000
    private let valueGrowthPercentage: Double = 2.94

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

    private let documents: [InvestmentDocument] = [
        InvestmentDocument(title: "Investment Memo"),
        InvestmentDocument(title: "Title Deed"),
        InvestmentDocument(title: "Projections"),
        InvestmentDocument(title: "Valuation Report"),
        InvestmentDocument(title: "Share Certificate"),
        InvestmentDocument(title: "Rental Contract"),
        InvestmentDocument(title: "Document D")
    ]

    private let countdownTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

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
        .onAppear {
            withdrawCountdown = investment.withdrawalSecondsRemaining ?? 0
        }
        .onReceive(countdownTimer) { _ in
            if withdrawCountdown > 0 {
                withdrawCountdown -= 1
            }
        }
        .sheet(isPresented: $showWithdrawConfirmation) {
            WithdrawConfirmationSheet(
                onConfirm: handleWithdrawConfirmed,
                onCancel: { showWithdrawConfirmation = false }
            )
            .presentationDetents([.height(340)])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Top Navigation Bar
    private var topNavigationBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 40, height: 40)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
            }
            Spacer()
        }
    }

    // MARK: - Image Carousel
    private var imageCarousel: some View {
        ZStack(alignment: .topLeading) {
            TabView(selection: $selectedImageIndex) {
                ForEach(0..<propertyImages.count, id: \.self) { index in
                    AsyncImage(url: URL(string: propertyImages[index])) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().aspectRatio(contentMode: .fill)
                        default:
                            Rectangle().fill(Color.gray.opacity(0.2))
                        }
                    }
                    .clipped()
                    .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))

            LeafIcon(
                iconName: investment.investmentStrategy.iconName,
                color: investment.investmentStrategy.color,
                imageOffset: CGPoint(x: -4, y: -2)
            )
            .padding(.top, 8)
            .padding(.leading, 8)
        }
        .clipped()
    }

    // MARK: - Content
    private var contentCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            statusBadges.padding(.top, 8)

            Text(investment.description)
                .font(.blinkerSemiBold(size: 20))
                .foregroundColor(.textVeryDarkGray)
                .multilineTextAlignment(.leading)

            propertyDetails

            if investment.canWithdraw && withdrawCountdown > 0 {
                withdrawButton
            }

            goToPropertyButton

            propertyValueCard
            liveUpdatesSection
            investmentAmountCard
            rentEarnedCard
            documentsSection
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Status Badges
    private var statusBadges: some View {
        HStack(spacing: 8) {
            statusPill(
                iconSystemName: "leaf.fill",
                text: "Funding",
                foreground: .secondaryGreen2,
                background: .secondaryGreen4
            )

            statusPill(
                iconSystemName: investment.status.iconName,
                text: investment.status.rawValue,
                foreground: investment.status.foregroundColor,
                background: investment.status.backgroundColor
            )
        }
    }

    private func statusPill(iconSystemName: String, text: String, foreground: Color, background: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: iconSystemName)
                .font(.system(size: 11, weight: .semibold))
            Text(text)
                .font(.blinkerSemiBold(size: 12))
        }
        .foregroundColor(foreground)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Property Details
    private var propertyDetails: some View {
        HStack(spacing: 8) {
            detailBadge(systemIcon: "bed.double", text: "1 Bed")
            detailDivider
            detailBadge(systemIcon: "chart.bar", text: "Stat #2")
            detailDivider
            Text("Downtown")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrownGray)
            Spacer()
        }
    }

    private var detailDivider: some View {
        Rectangle()
            .fill(Color.mortar3)
            .frame(width: 1, height: 12)
    }

    private func detailBadge(systemIcon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemIcon).font(.system(size: 12))
            Text(text).font(.blinker(size: 14))
        }
        .foregroundColor(.textDarkBrownGray)
    }

    // MARK: - Withdraw Investment Button
    private var withdrawButton: some View {
        Button { showWithdrawConfirmation = true } label: {
            HStack(spacing: 8) {
                Text("Withdraw Investment")
                    .font(.blinkerSemiBold(size: 16))
                Text(formatCountdown(withdrawCountdown))
                    .font(.blinkerSemiBold(size: 16))
                    .monospacedDigit()
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.primaryOrange)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Go to Property Button
    private var goToPropertyButton: some View {
        Button {
            Task { await handleGoToProperty() }
        } label: {
            HStack {
                Text("Go to Property").font(.blinkerSemiBold(size: 16))
                if isGoToPropertyLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.small)
                } else {
                    Image(systemName: "arrow.right").font(.system(size: 14, weight: .semibold))
                }
            }
            .foregroundColor(.textVeryDarkGray)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12).stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
        .disabled(isGoToPropertyLoading)
    }

    private func handleGoToProperty() async {
        isGoToPropertyLoading = true
        defer { isGoToPropertyLoading = false }

        if let propertyId = investment.propertyId,
           let response = try? await PropertiesService.shared.fetchPropertiesListV2(),
           let match = response.data.first(where: { UUID(uuidString: $0.id) == propertyId }),
           let card = PropertyCardModel(from: match) {
            propertiesPath = [.propertyDetails(propertyCard: card)]
        }
        generalSelectedTab = .properties
        dismiss()
    }

    // MARK: - Property Value Card
    private var propertyValueCard: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text("Initial Prop. Value")
                        .font(.blinker(size: 14))
                        .foregroundColor(.textDarkBrownGray)
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                        .foregroundColor(.textDarkBrownGray)
                }
                CurrencyText.semiBold(value: initialPropertyValue, size: 18, color: .textVeryDarkGray)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Text("Current Prop. Value")
                        .font(.blinker(size: 14))
                        .foregroundColor(.textDarkBrownGray)
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                        .foregroundColor(.textDarkBrownGray)
                }
                HStack(spacing: 6) {
                    CurrencyText.semiBold(value: currentPropertyValue, size: 18, color: .textVeryDarkGray)
                    Text("+\(String(format: "%.2f", valueGrowthPercentage))%")
                        .font(.blinkerSemiBold(size: 12))
                        .foregroundColor(.secondaryGreen2)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.secondaryGreen4)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.sand8, lineWidth: 1)
        )
    }

    // MARK: - Live Updates
    private var liveUpdatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Text("Live Updates")
                    .font(.blinkerBold(size: 18))
                    .foregroundColor(.black)
                Image(systemName: "arrow.up.right.square")
                    .font(.system(size: 14))
                    .foregroundColor(.black)
            }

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
                    .lineSpacing(2)

                houseProgressTimeline
                    .padding(.top, 8)
            }
            .padding(16)
            .background(Color.secondaryGreen4.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var houseProgressTimeline: some View {
        VStack(spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                ForEach(0..<3, id: \.self) { idx in
                    Image(systemName: "house.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.primaryOrange.opacity(idx == 0 ? 0.9 : 0.35))
                        .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { idx in
                    Circle()
                        .stroke(Color.mortar3, lineWidth: 1)
                        .background(
                            Circle().fill(idx == 0 ? Color.mortar3 : Color.clear)
                        )
                        .frame(width: 8, height: 8)
                    if idx < 2 {
                        Rectangle()
                            .fill(Color.mortar3.opacity(0.6))
                            .frame(height: 1)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .frame(maxWidth: 220)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    // MARK: - Investment Amount Card
    private var investmentAmountCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Investment Amount")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                Spacer()
                CurrencyText.semiBold(value: investment.investmentAmount, size: 18, color: .textVeryDarkGray)
            }

            Rectangle().fill(Color.sand8).frame(height: 0.5)

            metricRow(label: "Total Amount", value: formatCurrency(totalAmount))
            metricRow(label: "Share", value: "\(Int(sharePercentage))%")
            metricRow(label: "Est. Net Rental Return", value: "\(String(format: "%.2f", estNetRentalReturn))%")
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.sand8, lineWidth: 1)
        )
    }

    // MARK: - Rent Earned Card
    private var rentEarnedCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Rent Earned")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textDarkBrownGray)
                Spacer()
                CurrencyText.semiBold(value: rentEarned, size: 18, color: .textVeryDarkGray)
            }

            Rectangle().fill(Color.sand8).frame(height: 0.5)

            metricRow(label: "Total Annual Rent Earned", value: formatCurrency(totalAnnualRentEarned))
            metricRow(label: "Share", value: "\(String(format: "%.1f", rentSharePercentage))%")

            paymentRow(label: "Last Payment", date: lastPaymentDate, amount: lastPaymentAmount)
            paymentRow(label: "Next Payment", date: nextPaymentDate, amount: nextPaymentAmount)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.sand8, lineWidth: 1)
        )
    }

    private func paymentRow(label: String, date: String, amount: Double) -> some View {
        HStack(alignment: .center) {
            Text(label)
                .font(.blinker(size: 16))
                .foregroundColor(.textDarkBrownGray)
            Spacer()
            Text(date)
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrownGray)
            CurrencyText.semiBold(value: amount, size: 16, color: .textVeryDarkGray)
                .frame(minWidth: 90, alignment: .trailing)
        }
    }

    // MARK: - Documents
    private var documentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Documents")
                .font(.blinkerBold(size: 18))
                .foregroundColor(.black)

            HStack(spacing: 16) {
                Text("Download documents in:")
                    .font(.blinker(size: 14))
                    .foregroundColor(.textDarkBrownGray)
                languageRadio(.english)
                languageRadio(.arabic)
                Spacer()
            }

            DocumentTagFlow(documents: documents)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.sand8, lineWidth: 1)
        )
    }

    private func languageRadio(_ language: DocumentLanguage) -> some View {
        Button { documentLanguage = language } label: {
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .stroke(documentLanguage == language ? Color.primaryOrange : Color.mortar3, lineWidth: 1.5)
                        .frame(width: 16, height: 16)
                    if documentLanguage == language {
                        Circle().fill(Color.primaryOrange).frame(width: 9, height: 9)
                    }
                }
                Text(language.rawValue)
                    .font(.blinker(size: 14))
                    .foregroundColor(.textVeryDarkGray)
            }
        }
    }

    // MARK: - Helpers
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

    private func formatCountdown(_ seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    private func handleWithdrawConfirmed() {
        showWithdrawConfirmation = false
        onWithdrew?(investment.investmentAmount)
        dismiss()
    }
}

// MARK: - Document tag flow layout
private struct DocumentTagFlow: View {
    let documents: [InvestmentDocument]

    var body: some View {
        FlowLayout(spacing: 8, lineSpacing: 8) {
            ForEach(documents) { doc in
                // TODO: wire download to real document URL, honoring documentLanguage (English/عربي)
                Button {} label: {
                    Text(doc.title)
                        .font(.blinker(size: 14))
                        .foregroundColor(.textVeryDarkGray)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18).stroke(Color.mortar3, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
            }
        }
    }
}

// Simple flow layout that wraps children onto new lines when they run out of width.
private struct FlowLayout: Layout {
    let spacing: CGFloat
    let lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[CGSize]] = [[]]
        var rowWidths: [CGFloat] = [0]

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let currentRow = rows.count - 1
            let currentWidth = rowWidths[currentRow]
            let needed = currentWidth == 0 ? size.width : currentWidth + spacing + size.width
            if needed > maxWidth {
                rows.append([size])
                rowWidths.append(size.width)
            } else {
                rows[currentRow].append(size)
                rowWidths[currentRow] = needed
            }
        }

        let totalHeight = rows.enumerated().reduce(CGFloat(0)) { partial, entry in
            let rowHeight = entry.element.map(\.height).max() ?? 0
            return partial + rowHeight + (entry.offset == 0 ? 0 : lineSpacing)
        }
        let width = rowWidths.max() ?? 0
        return CGSize(width: min(width, maxWidth), height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.minX + maxWidth, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    NavigationStack {
        InvestmentDetailView(
            generalSelectedTab: .constant(.portfolio),
            propertiesPath: .constant([]),
            investment: PortfolioInvestment(
                id: UUID(),
                status: .vacant,
                description: "1 Bed in Canal Front Residences 4, Dubai Water Canal",
                investmentAmount: 125000,
                imageURL: nil,
                investmentStrategy: .capitalAppreciation,
                withdrawalSecondsRemaining: 47 * 3600 + 59 * 60 + 12
            )
        )
    }
}
