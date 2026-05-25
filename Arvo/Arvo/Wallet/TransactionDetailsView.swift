//
//  TransactionDetailsView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct TransactionDetailsView: View {
    let transaction: Transaction
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                CircledButton(type: .back) {
                    dismiss()
                }
                
                Spacer()
                
                Text("Transaction Details")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.sand2)
                
                Spacer()
                
                Color.clear
                    .frame(width: 40, height: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 8)
            
            ScrollView {
                VStack(spacing: 24) {
                    amountCard
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                    
                    transactionDetailsCard
                        .padding(.horizontal, 16)
                    
                    if transaction.iconType == .withdrawal {
                        WithdrawalStatusBannerView(transactionDate: transaction.date)
                            .padding(.horizontal, 16)
                    }
                    
                    if transaction.iconType == .rentPayment, let property = transaction.property {
                        propertyDetailsCard(property: property)
                            .padding(.horizontal, 16)
                    }
                    
                    Spacer(minLength: 100)
                }
            }
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
    }
    
    // MARK: - Amount Card (Deposited/Received)
    private var amountCard: some View {
        VStack(spacing: 8) {
            Text(amountCardTitle)
                .font(.blinker(size: 20))
                .foregroundColor(KYCColors.sand4)
            
            HStack(spacing: 12) {
                Image(designSystem: iconName)
                    .resizable()
                    .renderingMode(.original)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                
                CurrencyText.semiBold(value: Double(transaction.amount) ?? 0.0, size: 32)
                    .font(.blinkerBold(size: 30))
                    .foregroundColor(Color(hex: "#131313"))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .inset(by: 0.5)
                .stroke(Color(hex: "827B77").opacity(0.4), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var iconName: String {
        switch transaction.iconType {
        case .deposit:
            return "fi-deposit"
        case .withdrawal:
            return "fi-withdrawal"
        case .rentPayment:
            return "fi-rent-payment"
        case .investment:
            return "fi-deposit"
        case .rewards, .refund, .distribution:
            return "fi-deposit"
        case .fee:
            return "fi-withdrawal"
        }
    }
    
    private var amountCardTitle: String {
        switch transaction.iconType {
        case .deposit:
            return "Deposited"
        case .withdrawal:
            return "Withdrawal Amount"
        case .rentPayment:
            return "Received"
        case .investment:
            return "Invested"
        case .rewards:
            return "Rewards"
        case .refund:
            return "Refunded"
        case .distribution:
            return "Received"
        case .fee:
            return "Fee"
        }
    }
    
    private var iconBackgroundColor: Color {
        switch transaction.iconType {
        case .deposit:
            return Color(hex: "#4CAF50") // Green
        case .withdrawal:
            return Color(hex: "#FF9800") // Orange
        case .rentPayment:
            return Color(hex: "#757575") // Grey
        case .investment:
            return Color(hex: "#1D4ED8") // Blue
        case .rewards, .refund, .distribution:
            return Color(hex: "#4CAF50") // Green
        case .fee:
            return Color(hex: "#FF9800") // Orange
        }
    }
    
    // MARK: - Transaction Details Card
    private var transactionDetailsCard: some View {
        VStack(spacing: 0) {
            ForEach(detailItems, id: \.key) { item in
                HStack {
                    Text(item.key)
                        .font(.blinker(size: 16))
                        .foregroundColor(.sand5)
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        Text(item.value)
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundColor(KYCColors.sand4)
                        
                        if item.key == "Transaction ID" {
                            Button(action: {
                                // Copy to clipboard
                                UIPasteboard.general.string = transaction.transactionId
                            }) {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(KYCColors.sand4)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .background(Color(hex: "#FBFBF9"))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .inset(by: 0.5)
                .stroke(Color(hex: "827B77").opacity(0.4), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Detail Items
    private var detailItems: [(key: String, value: String)] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy, h:mm a"
        
        var items: [(key: String, value: String)] = [
            ("Status", transaction.status.displayName),
            ("Type", transactionTypeDisplay),
            ("Date", formatter.string(from: transaction.date)),
            ("Transaction ID", transaction.transactionId)
        ]
        
        if let depositedFrom = transaction.depositedFrom {
            items.append(("Deposited from", depositedFrom))
        }
        
        return items
    }
    
    private var transactionTypeDisplay: String {
        switch transaction.iconType {
        case .deposit:
            return "Deposit"
        case .withdrawal:
            return "Withdrawal"
        case .rentPayment:
            return "Rent Payment"
        case .investment:
            return "Investment"
        case .rewards:
            return "Rewards"
        case .refund:
            return "Refund"
        case .distribution:
            return "Distribution"
        case .fee:
            return "Fee"
        }
    }
    
    // MARK: - Property Details Card
    private func propertyDetailsCard(property: Property) -> some View {
        HStack(spacing: 16) {
            // Property Image
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 72, height: 72)
                    .overlay(
                        // Placeholder for property image
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    )
                
                // Leaf icon overlay
//                if property.hasLeafIcon {
//                    ZStack {
//                        Circle()
//                            .fill(Color.green)
//                            .frame(width: 20, height: 20)
//                        
//                        Image(systemName: "leaf.fill")
//                            .font(.system(size: 10, weight: .medium))
//                            .foregroundColor(.white)
//                    }
//                    .offset(x: -4, y: -4)
//                }
            }
            
            // Property Details
            VStack(alignment: .leading, spacing: 8) {
                Text(property.title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.sand2)
                    .lineLimit(1)
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Investment Amount")
                            .font(.blinker(size: 14))
                            .foregroundColor(KYCColors.sand4)
                        CurrencyText.semiBold(value: Double(property.investmentAmount) ?? 0.0, size: 16)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Monthly Rent")
                            .font(.blinker(size: 14))
                            .foregroundColor(KYCColors.sand4)
                        CurrencyText.semiBold(value: Double(property.monthlyRent) ?? 0.0, size: 16)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(16)
    }
}

private struct WithdrawalStatusBannerView: View {
    let transactionDate: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            progressLine
                .padding(.horizontal, 3)
            
            HStack(alignment: .top) {
                withdrawalStepColumn(
                    title: "Request\ninitiated",
                    date: withdrawalStepDates.requestInitiated,
                    alignment: .leading
                )
                
                Spacer(minLength: 24)
                
                withdrawalStepColumn(
                    title: "Withdrawal\nprocessed",
                    date: withdrawalStepDates.processed,
                    alignment: .center
                )
                
                Spacer(minLength: 24)
                
                withdrawalStepColumn(
                    title: "Funds available\nin your account",
                    date: withdrawalStepDates.available,
                    alignment: .trailing
                )
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
    }
    
    private var progressLine: some View {
        HStack(spacing: 3) {
            progressNode
            
            Rectangle()
                .fill(Color(hex: "#827B77").opacity(0.4))
                .frame(height: 1)
                .frame(maxWidth: .infinity)
            
            progressNode
            
            Rectangle()
                .fill(Color(hex: "#827B77").opacity(0.4))
                .frame(height: 1)
                .frame(maxWidth: .infinity)
            
            progressNode
        }
    }
    
    private var progressNode: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 16, height: 16)
                .overlay(
                    Circle()
                        .stroke(Color(hex: "#AFA7A2"), lineWidth: 1)
                )
            
            Image(designSystem: "withdrawal-progress-check")
                .resizable()
                .renderingMode(.original)
                .scaledToFit()
                .frame(width: 16, height: 16)
        }
    }
    
    private func withdrawalStepColumn(title: String, date: String, alignment: TextAlignment) -> some View {
        VStack(alignment: horizontalAlignment(for: alignment), spacing: 2) {
            Text(title)
                .font(.blinkerSemiBold(size: 12))
                .foregroundColor(.sand2)
                .multilineTextAlignment(alignment)
            
            Text(date)
                .font(.blinker(size: 12))
                .foregroundColor(.sand6)
                .multilineTextAlignment(alignment)
        }
        .frame(maxWidth: .infinity, alignment: frameAlignment(for: alignment))
    }
    
    private var withdrawalStepDates: (requestInitiated: String, processed: String, available: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        
        let requestDate = Calendar.current.date(byAdding: .day, value: -5, to: transactionDate) ?? transactionDate
        let availableDate = Calendar.current.date(byAdding: .day, value: 7, to: transactionDate) ?? transactionDate
        
        return (
            requestInitiated: formatter.string(from: requestDate),
            processed: formatter.string(from: transactionDate),
            available: formatter.string(from: availableDate)
        )
    }
    
    private func horizontalAlignment(for textAlignment: TextAlignment) -> HorizontalAlignment {
        switch textAlignment {
        case .leading:
            return .leading
        case .center:
            return .center
        case .trailing:
            return .trailing
        }
    }
    
    private func frameAlignment(for textAlignment: TextAlignment) -> Alignment {
        switch textAlignment {
        case .leading:
            return .leading
        case .center:
            return .center
        case .trailing:
            return .trailing
        }
    }
}
