//
//  PropertyFundingRow.swift
//  DesignSystem
//
//  A property summary row that shows funding progress (invested / total) and a
//  per-property funding status pill, instead of the beds / area specs shown by
//  `PropertyThumbnailRow`. Used by the order/investment detail Properties list.
//

import SwiftUI

/// A compact property row: thumbnail + name + "invested / total" funding +
/// a funding status pill.
///
/// The outer card padding and border are applied by callers; this component
/// renders only the inner HStack.
public struct PropertyFundingRow: View {

    // MARK: - Properties

    private let imageURL: URL?
    private let name: String
    private let investedValue: Double
    private let totalValue: Double
    private let statusText: String
    private let statusDotColor: Color
    private let investmentStrategy: InvestmentStrategy?

    // MARK: - Initialization

    /// Creates a property funding row.
    /// - Parameters:
    ///   - imageURL: Remote URL for the property photo. `nil` shows a placeholder.
    ///   - name: Property display name.
    ///   - investedValue: Amount invested so far, in major units.
    ///   - totalValue: Total committed amount, in major units.
    ///   - statusText: Funding status label, e.g. `"Partially Funded"`.
    ///   - statusDotColor: Colour of the status pill's leading dot.
    ///   - investmentStrategy: When provided, overlays the strategy leaf icon.
    public init(
        imageURL: URL?,
        name: String,
        investedValue: Double,
        totalValue: Double,
        statusText: String,
        statusDotColor: Color,
        investmentStrategy: InvestmentStrategy? = nil
    ) {
        self.imageURL = imageURL
        self.name = name
        self.investedValue = investedValue
        self.totalValue = totalValue
        self.statusText = statusText
        self.statusDotColor = statusDotColor
        self.investmentStrategy = investmentStrategy
    }

    // MARK: - Body

    public var body: some View {
        HStack(spacing: 8) {
            PropertyThumbnail(imageURL: imageURL, investmentStrategy: investmentStrategy)
            VStack(alignment: .leading, spacing: 8) {
                Text(name)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                fundingRow
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Subviews

    private var fundingRow: some View {
        HStack(spacing: 8) {
            fundingText
            Spacer(minLength: 8)
            StatusPill(text: statusText, style: .neutral, dotColor: statusDotColor)
        }
    }

    private var fundingText: some View {
        HStack(spacing: 2) {
            CurrencyText.semiBold(value: investedValue, size: 14, color: Color.textVeryDarkGray)
            Text("/")
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(Color.textVeryDarkGray)
            CurrencyText.semiBold(value: totalValue, size: 14, color: Color.textVeryDarkGray)
        }
    }
}
