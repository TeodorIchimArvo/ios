//
//  OrderInvestmentDetailView.swift
//  Arvo
//
//  Full-page order/investment detail screen, driven by an order id. Zero
//  rewards-specific types — reusable from any feature that navigates to an
//  order detail (Rewards activity list, Wallet history, etc.).
//
//  Layout (Figma frame 437:63208):
//    • Back button only in nav bar — no centred title.
//    • ScrollView, padding 12, sections spaced 16.
//    • Sections: Header card → Properties → Payment Method →
//      Wire Transfer Details (optional) → Details → Transactions → Cancel.
//

import DesignSystem
import SwiftUI

// MARK: - Root View

struct OrderInvestmentDetailView: View {

    // MARK: - Properties

    @StateObject private var viewModel: OrderInvestmentDetailViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Initialization

    /// The convenience init lets callers pass only the order id; the adapter
    /// resolves `.shared` in the signature default only — never in the body.
    init(
        orderId: UUID,
        focusedInvestmentId: UUID? = nil
    ) {
        _viewModel = StateObject(
            wrappedValue: OrderInvestmentDetailViewModel(
                orderId: orderId,
                focusedInvestmentId: focusedInvestmentId
            )
        )
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            navigationBar
            contentArea
        }
        .background(Color.uiBackground)
        .navigationBarHidden(true)
        .task { await viewModel.load() }
    }

    // MARK: - Navigation Bar

    /// Back button only — no centred title per Figma spec.
    private var navigationBar: some View {
        HStack {
            CircledButton(type: .back) { dismiss() }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - Content Area

    @ViewBuilder
    private var contentArea: some View {
        if viewModel.isLoading && viewModel.presentation == nil {
            loadingView
        } else if let error = viewModel.loadError, viewModel.presentation == nil {
            errorView(message: error)
        } else if let detail = viewModel.presentation {
            detailScrollView(detail: detail)
        } else {
            loadingView
        }
    }

    private var loadingView: some View {
        VStack {
            Spacer()
            AnimatedLoader(size: 48)
            Spacer()
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Text(message)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button {
                Task { await viewModel.load() }
            } label: {
                Text(NSLocalizedString("wallet.error.retry", comment: ""))
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.strokeSoft200, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            Spacer()
        }
    }

    private func detailScrollView(detail: OrderInvestmentDetailPresentation) -> some View {
        ScrollView(.vertical) {
            VStack(spacing: 16) {
                OrderHeaderCard(detail: detail)
                PropertiesSection(detail: detail)
                PaymentMethodSection(detail: detail)
                if let wireDetails = detail.wireDetails {
                    WireTransferDetailsSection(wire: wireDetails)
                }
                DetailsSection(detail: detail)
                TransactionsSection(detail: detail)
                if detail.showCancelFooter {
                    CancelFooterView(
                        isCancelling: viewModel.isCancelling,
                        onCancel: { Task { await viewModel.cancelInvestment() } }
                    )
                }
                Spacer(minLength: 100)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
    }
}

// MARK: - Header Card

/// Centered card: icon chip, property title + optional "+N" chip, status pill,
/// investment total box.
private struct OrderHeaderCard: View {
    let detail: OrderInvestmentDetailPresentation

    var body: some View {
        VStack(spacing: 6) {
            iconChip
            VStack(spacing: 12) {
                titleRow
                StatusPill(
                    text: detail.statusPillText,
                    style: .neutral,
                    dotColor: detail.statusPillDotColor
                )
            }
            .padding(.bottom, 12)
            investmentTotalBox
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
    }

    private var titleRow: some View {
        HStack(spacing: 8) {
            Text(detail.propertyTitle)
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(Color.textVeryDarkGray)
                .multilineTextAlignment(.center)
                .lineLimit(1)
            if detail.extraPropertyCount > 0 {
                extraCountChip
            }
        }
    }

    /// "+N" count chip: 24×24 `#F7F7F7` circle, `#262626` text.
    private var extraCountChip: some View {
        Text("+\(detail.extraPropertyCount)")
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(Color.stateFadedDark)
            .frame(width: 24, height: 24)
            .background(Color.bgSurface800)
            .clipShape(Circle())
    }

    /// Small 24×24 icon chip with info-blue background (Figma `fi:investing`).
    private var iconChip: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.alertInformationBackground)
                .frame(width: 24, height: 24)
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.alertInformationIcon)
        }
    }

    /// Full-width amount box: `#F7F7F7` bg, `#EBEBEB` border.
    private var investmentTotalBox: some View {
        HStack(spacing: 8) {
            Text(NSLocalizedString("order.detail.investmentTotal", comment: ""))
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textDarkBrownGray)
            Spacer(minLength: 8)
            CurrencyText.semiBold(
                value: detail.investmentTotalValue,
                size: 20,
                color: Color.textVeryDarkGray
            )
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.bgSurface800)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.strokeSoft100, lineWidth: 1)
        }
    }
}

// MARK: - Section Label

/// Small section label: blinkerSemiBold 14, textSoft300.
private struct SectionLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(Color.textSoft300)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)
    }
}

// MARK: - Card Modifier

/// White card with the standard hairline border and radius shared by the
/// Properties, Payment, Details, and Transactions sections.
private struct SectionCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(16)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.strokeSoft100, lineWidth: 1)
            }
    }
}

private extension View {
    func sectionCard() -> some View { modifier(SectionCard()) }
}

// MARK: - Properties Section

private struct PropertiesSection: View {
    let detail: OrderInvestmentDetailPresentation

    var body: some View {
        guard !detail.properties.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 6) {
                SectionLabel(title: NSLocalizedString("order.detail.properties", comment: ""))
                VStack(spacing: 8) {
                    ForEach(detail.properties) { property in
                        PropertyFundingRow(
                            imageURL: property.imageURL,
                            name: property.name,
                            investedValue: property.investedValue,
                            totalValue: property.totalValue,
                            statusText: property.statusText,
                            statusDotColor: property.statusDotColor,
                            investmentStrategy: property.investmentStrategy
                        )
                        .sectionCard()
                    }
                }
            }
        )
    }
}

// MARK: - Payment Method Section

private struct PaymentMethodSection: View {
    let detail: OrderInvestmentDetailPresentation

    var body: some View {
        guard !detail.paymentMethods.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 6) {
                SectionLabel(title: NSLocalizedString("order.detail.paymentMethod", comment: ""))
                ForEach(detail.paymentMethods) { row in
                    PaymentRow(row: row)
                }
            }
        )
    }
}

/// Single payment-method row: icon chip + label + amount.
private struct PaymentRow: View {
    let row: PaymentRowPresentation

    var body: some View {
        HStack(spacing: 8) {
            iconChip
            Text(row.label)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textVeryDarkGray)
                .lineLimit(1)
            Spacer(minLength: 8)
            CurrencyText.semiBold(
                value: row.amountValue,
                size: 16,
                color: Color.textVeryDarkGray
            )
        }
        .sectionCard()
    }

    /// 32×32 icon chip: `#FBFBF9` bg, `#EBEBEB` border.
    private var iconChip: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.cardBackgroundLight)
                .frame(width: 32, height: 32)
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.strokeSoft100, lineWidth: 1)
                }
            Image(systemName: symbolName)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color.textDarkBrownGray)
        }
    }

    private var symbolName: String {
        switch row.icon {
        case .wire:
            return "building.columns"
        case .rewards:
            return "rosette"
        case .card:
            return "creditcard"
        case .wallet:
            return "wallet.pass"
        case .applePay:
            return "apple.logo"
        case .googlePay:
            return "g.circle"
        }
    }
}

// MARK: - Wire Transfer Details Section

/// Collapsible bank-details section. Only shown when `wireDetails` is present.
private struct WireTransferDetailsSection: View {
    let wire: WireDetailsPresentation
    @State private var isExpanded: Bool = true

    private var rows: [(label: String, value: String)] {
        [
            (NSLocalizedString("order.detail.wire.referenceCode", comment: ""), wire.referenceCode),
            (NSLocalizedString("order.detail.wire.beneficiary", comment: ""), wire.beneficiary),
            (NSLocalizedString("order.detail.wire.bankName", comment: ""), wire.bankName),
            (NSLocalizedString("order.detail.wire.accountNumber", comment: ""), wire.accountNumber),
            (NSLocalizedString("order.detail.wire.iban", comment: ""), wire.iban),
            (NSLocalizedString("order.detail.wire.swiftCode", comment: ""), wire.swiftCode),
            (NSLocalizedString("order.detail.wire.branchName", comment: ""), wire.branchName),
            (NSLocalizedString("order.detail.wire.beneficiaryName", comment: ""), wire.beneficiaryName)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if isExpanded {
                card
            }
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text(NSLocalizedString("order.detail.wire.title", comment: ""))
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(Color.textSoft300)
            Spacer(minLength: 8)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
            } label: {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.textDarkBrownGray)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(rows, id: \.label) { row in
                detailRow(label: row.label, value: row.value)
            }
            infoNote
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgWeak25)
        .cornerRadius(16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.stateInformationLight, lineWidth: 1)
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
            Spacer(minLength: 8)
            HStack(alignment: .top, spacing: 6) {
                Text(value)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(Color.textVeryDarkGray)
                    .multilineTextAlignment(.trailing)
                CopyButton(value: value, size: 16)
            }
        }
        .padding(.vertical, 4)
    }

    private var infoNote: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(Color.alertInformationIcon)
            Text(NSLocalizedString("order.detail.wire.info", comment: ""))
                .font(.blinker(size: 12))
                .foregroundColor(Color.alertInformationText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(Color.alertInformationBackground)
        .cornerRadius(8)
    }
}

// MARK: - Details Section

private struct DetailsSection: View {
    let detail: OrderInvestmentDetailPresentation

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(title: NSLocalizedString("order.detail.details", comment: ""))
            detailsCard
        }
    }

    private var detailsCard: some View {
        VStack(spacing: 12) {
            investmentIdRow
            creationDateRow
        }
        .sectionCard()
    }

    private var investmentIdRow: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(NSLocalizedString("order.detail.investmentId", comment: ""))
                .font(.blinker(size: 16))
                .foregroundColor(Color.textDarkBrownGray)
            Spacer(minLength: 8)
            HStack(spacing: 8) {
                Text(detail.investmentId)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
                    .lineLimit(1)
                    .truncationMode(.middle)
                CopyButton(value: detail.investmentId)
            }
        }
        .padding(.vertical, 4)
    }

    private var creationDateRow: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(NSLocalizedString("order.detail.creationDate", comment: ""))
                .font(.blinker(size: 16))
                .foregroundColor(Color.textDarkBrownGray)
            Spacer(minLength: 8)
            Text(detail.creationDateText)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textVeryDarkGray)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Transactions Section

private struct TransactionsSection: View {
    let detail: OrderInvestmentDetailPresentation

    var body: some View {
        guard !detail.transactionRows.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 6) {
                SectionLabel(title: NSLocalizedString("order.detail.transactions", comment: ""))
                transactionsList
            }
        )
    }

    private var transactionsList: some View {
        VStack(spacing: 8) {
            ForEach(detail.transactionRows) { row in
                TransactionRow(row: row)
                    .sectionCard()
            }
        }
    }
}

// MARK: - Transaction Row

/// Single transaction row: StatusPill + date on top, title + amount below.
private struct TransactionRow: View {
    let row: TransactionRowPresentation

    var body: some View {
        VStack(spacing: 4) {
            topRow
            bottomRow
        }
    }

    private var topRow: some View {
        HStack {
            StatusPill(text: row.statusPillText, style: row.statusPillStyle)
            Spacer(minLength: 8)
            Text(row.dateText)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
        }
    }

    private var bottomRow: some View {
        HStack {
            Text(row.title)
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)
                .lineLimit(1)
            Spacer(minLength: 8)
            CurrencyText.semiBold(
                value: row.amountValue,
                size: 16,
                color: Color.textVeryDarkGray
            )
        }
    }
}

// MARK: - Cancel Footer

private struct CancelFooterView: View {
    let isCancelling: Bool
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(NSLocalizedString("order.detail.cancelNote", comment: ""))
                .font(.blinker(size: 14))
                .foregroundColor(Color.textVeryDarkGray)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onCancel) {
                Group {
                    if isCancelling {
                        AnimatedLoader(size: 20)
                    } else {
                        Text(NSLocalizedString("order.detail.cancel", comment: ""))
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundColor(Color.textVeryDarkGray)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(isCancelling)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgSurface800)
        .cornerRadius(8)
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.strokeSoft100, lineWidth: 1)
        }
    }
}
