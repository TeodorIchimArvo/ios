//
//  PropertyFundingInfoSheet.swift
//  Arvo
//
//  Created by Farid Shabonov on 29.03.2026.
//

import DesignSystem
import SwiftUI

// MARK: - Property Funding Info Sheet

struct PropertyFundingInfoSheet: View {

    var body: some View {
        VStack(spacing: 0) {
            headerBar

            Text("The remaining amount needed to fully fund this property. This includes the property price as well as transaction costs and fees such as the title deed transfer fee, trustee costs, and Arvo fees.\n\nThe full breakdown can be seen in the Financials or in the Projections document.")
                .font(.blinker(size: 14))
                .foregroundStyle(Color.black)
                .padding(16)

            footerBar
        }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack {
            Text("Property Funding")
                .font(.blinkerSemiBold(size: 24))
                .foregroundStyle(Color.textVeryDarkGray)
            Spacer()
        }
        .padding(16)
    }

    // MARK: - Footer

    private var footerBar: some View {
        VStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.gray)
                .frame(width: 64, height: 4)
        }
        .padding(.top, 6)
        .padding(.bottom, 12)
    }
}

// MARK: - Preview

#Preview("Property Funding Info") {
    PropertyFundingInfoSheet()
        .background(Color.uiBackground)
}
