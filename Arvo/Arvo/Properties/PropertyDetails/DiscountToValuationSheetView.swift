//
//  DiscountToValuationSheetView.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.03.2026.
//

import DesignSystem
import SwiftUI

struct DiscountToValuationSheetView: View {
    let onDismiss: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Handle bar
                handleBar

                // Header
                header

                // Body content
                bodyContent
            }
        }
        .scrollIndicators(.hidden)
        .background(Color.uiBackground)
    }

    // MARK: - Handle Bar

    private var handleBar: some View {
        VStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.mortar2)
                .frame(width: 64, height: 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
        .padding(.bottom, 12)
        .padding(.horizontal, 16)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("We Share the Valuation Discount")
                .font(.blinkerSemiBold(size: 24))
                .foregroundStyle(Color.sand2)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Body Content

    private var bodyContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 12) {
                // GIF placeholder
                gifPlaceholder

                // Description text
                Text("By law, properties sold on Arvo can only be listed at or below valuation. When we negotiate a better purchase price, we always split the upside with you 50/50.")
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.sand2)
                    .tracking(-0.14)

                // "We Win when You Win" + graphic
                weWinSection
            }

            // "Got it" button
            gotItButton
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 24)
    }

    // MARK: - GIF Placeholder

    private var gifPlaceholder: some View {
        RoundedRectangle(cornerRadius: 8)
            .stroke(
                Color.purple.opacity(0.4),
                style: StrokeStyle(lineWidth: 2, dash: [6, 4])
            )
            .background(Color.purple.opacity(0.01))
            .frame(height: 264)
            .overlay {
                Text("To replace with GIF")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.sand2)
                    .tracking(-0.16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - We Win Section

    private var weWinSection: some View {
        HStack(spacing: 12) {
            Text("We Win when You Win.")
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.sand2)
                .tracking(-0.16)

            Spacer()

            Image.valuationDiscountGraphic
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 126, height: 73)
        }
    }

    // MARK: - Got It Button

    private var gotItButton: some View {
        Button(action: onDismiss) {
            Text("Got it")
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDark)
                .tracking(-0.16)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.mortar3, lineWidth: 1)
                )
        }
    }
}

// MARK: - Preview

#Preview {
    DiscountToValuationSheetView(onDismiss: {})
}
