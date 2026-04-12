//
//  PropertyDetailSummarySection.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import Networking
import SwiftUI

// MARK: - Property Summary Section

struct PropertyDetailSummarySection: View {
    let property: PropertyDetailsModel?

    var body: some View {
        FlowLayout(spacing: 8) {
            specItem(icon: Image.propertyType, text: property?.propertyType ?? "")
            specDivider
            specItem(icon: Image.propertyStatus, text: property?.status ?? "")
            specDivider
            specItem(icon: Image.squareMeter, text: "\(Int(property?.size ?? 0)) sq. ft.")
            specDivider
            specItem(
                icon: Image.uaeFlag.resizable().scaledToFit().frame(width: 18, height: 18),
                text: property?.location ?? ""
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var specDivider: some View {
        Rectangle()
            .fill(Color.sand7)
            .frame(width: 1, height: 20)
    }

    private func specItem(icon: some View, text: String) -> some View {
        HStack(spacing: 4) {
            icon
                .foregroundStyle(Color.textDarkBrownGray)
            Text(text)
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.textDarkBrownGray)
        }
    }
}

// MARK: - Distance Map Section

struct PropertyDetailDistanceMapSection: View {
    let property: PropertyDetailsModel?
    let onViewMap: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(property?.distanceFromLandmark ?? "")
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundStyle(.black)

                Text("Away from \(property?.landmark ?? "")")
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

                Button(action: onViewMap) {
                    Text("View on Map")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(.black)
                        .padding(16)
                        .background(Color.cardFillMedium)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.cardOutlineBright, lineWidth: 1)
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
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }
}
