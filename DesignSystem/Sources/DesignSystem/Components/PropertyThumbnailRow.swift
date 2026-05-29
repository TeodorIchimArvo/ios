//
//  PropertyThumbnailRow.swift
//  DesignSystem
//
//  A compact property summary row: a square thumbnail (with optional
//  investment-strategy leaf overlay) next to the property name and its
//  beds / area specs. Shared by the rewards "Related Property" detail row
//  and the order/investment detail screen's Properties card.
//

import SwiftUI

/// A compact property summary row (thumbnail + name + beds/area specs).
///
/// The outer card padding and border are applied by callers; this component
/// renders only the thumbnail + texts HStack.
public struct PropertyThumbnailRow: View {

    // MARK: - Properties

    private let imageURL: URL?
    private let name: String
    /// Pre-formatted beds label, e.g. `"1 Bed"` / `"Studio"`.
    private let bedsText: String
    /// Pre-formatted area label, e.g. `"1,002 sq. ft."`. Area is not money —
    /// the caller groups thousands itself; do not route through `AmountFormatter`.
    private let areaText: String
    /// When provided, overlays the strategy leaf icon on the thumbnail.
    private let investmentStrategy: InvestmentStrategy?

    // MARK: - Initialization

    /// Creates a property thumbnail row.
    /// - Parameters:
    ///   - imageURL: Remote URL for the property photo. `nil` shows a placeholder.
    ///   - name: Property display name.
    ///   - bedsText: Pre-formatted beds label, e.g. `"2 Bed"` or `"Studio"`.
    ///   - areaText: Pre-formatted area label, e.g. `"1,002 sq. ft."`.
    ///   - investmentStrategy: When provided, overlays the strategy leaf icon on the thumbnail.
    public init(
        imageURL: URL?,
        name: String,
        bedsText: String,
        areaText: String,
        investmentStrategy: InvestmentStrategy? = nil
    ) {
        self.imageURL = imageURL
        self.name = name
        self.bedsText = bedsText
        self.areaText = areaText
        self.investmentStrategy = investmentStrategy
    }

    // MARK: - Body

    public var body: some View {
        HStack(spacing: 8) {
            PropertyThumbnail(imageURL: imageURL, investmentStrategy: investmentStrategy)
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(Color.textVeryDarkGray)
                    .lineLimit(1)
                    .truncationMode(.tail)
                specs
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Subviews

    private var specs: some View {
        HStack(spacing: 4) {
            bedsSpec
            Text("|")
                .font(.system(size: 18))
                .foregroundColor(Color.coolGray20)
            areaSpec
        }
    }

    private var bedsSpec: some View {
        HStack(spacing: 4) {
            Image(systemName: "bed.double")
                .frame(width: 20, height: 20)
                .foregroundColor(Color.textDarkBrownGray)
            Text(bedsText)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
        }
    }

    private var areaSpec: some View {
        HStack(spacing: 4) {
            Image(systemName: "square.dashed")
                .frame(width: 20, height: 20)
                .foregroundColor(Color.textDarkBrownGray)
            Text(areaText)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
        }
    }
}
