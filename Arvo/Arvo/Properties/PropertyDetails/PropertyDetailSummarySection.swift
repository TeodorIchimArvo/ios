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
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 4) {
                    Image.propertyType
                        .foregroundStyle(Color.textDarkBrownGray)
                    Text(property?.propertyType ?? "")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.textDarkBrownGray)
                }

                Text(" | ")
                    .foregroundStyle(Color.gray)

                HStack(spacing: 4) {
                    Image.propertyStatus
                        .foregroundStyle(Color.textDarkBrownGray)
                    Text(property?.status ?? "")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.textDarkBrownGray)
                }

                Text(" | ")
                    .foregroundStyle(.gray)

                HStack(spacing: 4) {
                    Image.squareMeter
                        .foregroundStyle(Color.textDarkBrownGray)
                    Text("\(Int(property?.size ?? 0)) sq. ft.")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.textDarkBrownGray)
                }

                Text(" | ")
                    .foregroundStyle(.gray)
            }

            HStack(spacing: 4) {
                Image.uaeFlag
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                Text(property?.location ?? "")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)
            }
        }
        .frame(alignment: .leading)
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
                            .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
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
