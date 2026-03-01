//
//  PendingInvestmentDetailView.swift
//  Arvo
//
//  Created by Konrad on 17.01.2026.
//

import SwiftUI
import DesignSystem

struct PendingInvestmentItem: Identifiable {
    let id = UUID()
    let title: String
    let investmentAmount: Double
    let imageURL: String?
    let latestFundingDate: Date
    let shareCertificatesDate: Date
    let firstRentalPaymentDate: Date
}

struct PendingInvestmentDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var generalSelectedTab: AppTab

    // Mock data
    private let totalInvestmentAmount: Double = 18867
    private let bricksPoints: Int = 160

    private let pendingItems: [PendingInvestmentItem] = [
        PendingInvestmentItem(
            title: "1 Bed in Canal Front Residences 4, D...",
            investmentAmount: 12000,
            imageURL: "https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=400",
            latestFundingDate: createDate(year: 2025, month: 10, day: 15),
            shareCertificatesDate: createDate(year: 2025, month: 10, day: 30),
            firstRentalPaymentDate: createDate(year: 2025, month: 11, day: 30)
        ),
        PendingInvestmentItem(
            title: "1 Bed in Canal Front Residences 4, D...",
            investmentAmount: 6000,
            imageURL: "https://images.unsplash.com/photo-1518684079-3c830dcef090?w=400",
            latestFundingDate: createDate(year: 2025, month: 10, day: 15),
            shareCertificatesDate: createDate(year: 2025, month: 10, day: 30),
            firstRentalPaymentDate: createDate(year: 2025, month: 11, day: 30)
        )
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Summary Card
                summaryCard
                    .padding(.top, 16)

                // Pending Investment Items
                ForEach(pendingItems) { item in
                    pendingItemCard(item)
                }

                Spacer(minLength: 140)
            }
            .padding(.horizontal, 16)
        }
        .background(Color.uiBackground)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                }
            }

            ToolbarItem(placement: .principal) {
                Text("Your investment is pending")
                    .font(.blinkerBold(size: 18))
                    .foregroundColor(.black)
            }
        }
    }

    // MARK: - Summary Card
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Investment Amount and Bricks Points
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Investment Amount")
                        .font(.blinker(size: 16))
                        .foregroundColor(.textDarkBrownGray)

                    CurrencyText.semiBold(value: totalInvestmentAmount, size: 24, color: .textVeryDarkGray)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    Text("Bricks Points")
                        .font(.blinker(size: 16))
                        .foregroundColor(.textDarkBrownGray)

                    HStack(spacing: 4) {
                        Image.arvoLogo
                            .resizable()
                            .frame(width: 20, height: 20)

                        Text("\(bricksPoints)")
                            .font(.blinkerSemiBold(size: 24))
                            .foregroundColor(.textVeryDarkGray)
                    }
                }
            }

            // Info message
            Text("If you have already transferred the outstanding amount then allow up to ")
                .font(.blinker(size: 16))
                .foregroundColor(.textVeryDarkGray)
            + Text("3 business days")
                .font(.blinkerBold(size: 16))
                .foregroundColor(.textVeryDarkGray)
            + Text(" for the funds to be received and the investment to be confirmed!")
                .font(.blinker(size: 16))
                .foregroundColor(.textVeryDarkGray)

            // Buttons
            VStack(spacing: 12) {
                PrimaryButton(
                    title: "Go to My Portfolio",
                    style: .primary,
                    widthMode: .fullWidth,
                    action: {
                        generalSelectedTab = .portfolio
                        dismiss()
                    }
                )

                PrimaryButton(
                    title: "Payment Details",
                    style: .secondary,
                    widthMode: .fullWidth,
                    action: {
                        // Handle payment details
                    }
                )
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Pending Item Card
    private func pendingItemCard(_ item: PendingInvestmentItem) -> some View {
        VStack(spacing: 16) {
            // Property info row
            HStack(alignment: .top, spacing: 12) {
                // Property Image with Leaf Icon
                ZStack(alignment: .topLeading) {
                    if let imageURL = item.imageURL, let url = URL(string: imageURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .clipped()
                            case .failure:
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                            @unknown default:
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                            }
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.2))
                    }
                }
                .frame(width: 72, height: 72)
                .cornerRadius(12)

                // Property details
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.textVeryDarkGray)
                        .lineLimit(1)

                    Text("Investment Amount")
                        .font(.blinker(size: 16))
                        .foregroundColor(.textDarkBrownGray)

                    CurrencyText.semiBold(value: item.investmentAmount, size: 16, color: .textVeryDarkGray)
                }

                Spacer()
            }

            // Timeline
            timelineView(item: item)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Timeline View
    private func timelineView(item: PendingInvestmentItem) -> some View {
        HStack(alignment: .top, spacing: 0) {
            // Step 1 - Latest funding date (completed)
            timelineStep(
                title: "Latest\nfunding date",
                date: item.latestFundingDate,
                isCompleted: true,
                isFirst: true,
                isLast: false
            )

            // Step 2 - Share certificates issued (pending)
            timelineStep(
                title: "Share certificates\nissued",
                date: item.shareCertificatesDate,
                isCompleted: false,
                isFirst: false,
                isLast: false
            )

            // Step 3 - First Rental Payment (pending)
            timelineStep(
                title: "First Rental\nPayment",
                date: item.firstRentalPaymentDate,
                isCompleted: false,
                isFirst: false,
                isLast: true
            )
        }
    }

    private func timelineStep(
        title: String,
        date: Date,
        isCompleted: Bool,
        isFirst: Bool,
        isLast: Bool
    ) -> some View {
        VStack(spacing: 8) {
            // Circle and line
            HStack(spacing: 0) {
                if !isFirst {
                    Rectangle()
                        .fill(isCompleted ? Color.gray.opacity(0.3) : Color.gray.opacity(0.3))
                        .frame(height: 2)
                }

                ZStack {
                    Circle()
                        .fill(isCompleted ? Color.white : Color.gray.opacity(0.2))
                        .frame(width: 24, height: 24)
                        .overlay(
                            Circle()
                                .stroke(isCompleted ? Color.gray.opacity(0.3) : Color.primaryOrange.opacity(0.3), lineWidth: 2)
                        )

                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.gray)
                    } else {
                        Circle()
                            .fill(Color.primaryOrange.opacity(0.5))
                            .frame(width: 8, height: 8)
                    }
                }

                if !isLast {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 2)
                }
            }

            // Title
            Text(title)
                .font(.blinkerSemiBold(size: 12))
                .foregroundColor(.textVeryDarkGray)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            // Date
            Text(formatDate(date))
                .font(.blinker(size: 12))
                .foregroundColor(.outline1)
        }
        .frame(maxWidth: .infinity)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

private func createDate(year: Int, month: Int, day: Int) -> Date {
    var components = DateComponents()
    components.year = year
    components.month = month
    components.day = day
    return Calendar.current.date(from: components) ?? Date()
}

#Preview {
    NavigationStack {
        PendingInvestmentDetailView(generalSelectedTab: .constant(.portfolio))
    }
}
