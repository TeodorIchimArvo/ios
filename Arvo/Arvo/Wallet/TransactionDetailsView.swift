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
        ScrollView {
            VStack(spacing: 24) {
                // Amount Card (Deposited/Received)
                amountCard
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                
                // Transaction Details Card
                transactionDetailsCard
                    .padding(.horizontal, 16)
                
                // Property Details Card (only for rent payments)
                if transaction.iconType == .rentPayment, let property = transaction.property {
                    propertyDetailsCard(property: property)
                        .padding(.horizontal, 16)
                }
                
                Spacer(minLength: 100) // Space for tab bar
            }
        }
        .background(Color(hex: "#F4F4F1")) // Light beige background
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                CircledButton(type: .back) {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Transaction Details")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
        }
    }
    
    // MARK: - Amount Card (Deposited/Received)
    private var amountCard: some View {
        VStack(spacing: 16) {
            Text(transaction.iconType == .rentPayment ? "Received" : "Deposited")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.buttonDarkGray)
            
            HStack(spacing: 12) {
                // Icon based on transaction type
                ZStack {
                    Circle()
                        .fill(iconBackgroundColor)
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: iconName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(iconColor)
                }
                
                CurrencyText.bold(value: Double(transaction.amount) ?? 0.0, size: 32)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var iconName: String {
        switch transaction.iconType {
        case .deposit:
            return "arrow.left"
        case .withdrawal:
            return "arrow.right"
        case .rentPayment:
            return "creditcard"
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
        }
    }
    
    private var iconColor: Color {
        return .white
    }
    
    // MARK: - Transaction Details Card
    private var transactionDetailsCard: some View {
        VStack(spacing: 0) {
            ForEach(detailItems, id: \.key) { item in
                HStack {
                    Text(item.key)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.buttonDarkGray)
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        Text(item.value)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                        
                        if item.key == "Transaction ID" {
                            Button(action: {
                                // Copy to clipboard
                                UIPasteboard.general.string = transaction.transactionId
                            }) {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.buttonDarkGray)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                if item.key != detailItems.last?.key {
                    Divider()
                        .background(Color.secondaryGray.opacity(0.3))
                        .padding(.horizontal, 20)
                }
            }
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Detail Items
    private var detailItems: [(key: String, value: String)] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy, h:mm a"
        
        var items: [(key: String, value: String)] = [
            ("Status", transaction.status.rawValue),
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
        }
    }
    
    // MARK: - Property Details Card
    private func propertyDetailsCard(property: Property) -> some View {
        HStack(spacing: 16) {
            // Property Image
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 80, height: 60)
                    .overlay(
                        // Placeholder for property image
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    )
                
                // Leaf icon overlay
                if property.hasLeafIcon {
                    ZStack {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 20, height: 20)
                        
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .offset(x: -4, y: -4)
                }
            }
            
            // Property Details
            VStack(alignment: .leading, spacing: 8) {
                Text(property.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
                    .lineLimit(2)
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Investment Amount")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                        CurrencyText.semiBold(value: Double(property.investmentAmount) ?? 0.0, size: 14)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Monthly Rent")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                        CurrencyText.semiBold(value: Double(property.monthlyRent) ?? 0.0, size: 14)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    TransactionDetailsView(transaction: Transaction(
        description: "VISA ****5933",
        status: .completed,
        amount: "500",
        date: Date(),
        iconType: .rentPayment,
        transactionId: "463636",
        depositedFrom: nil,
        property: Property(
            title: "1 Bed in Canal Front Residences 4, D...",
            imageName: "canal_front_residences",
            investmentAmount: "24000",
            monthlyRent: "500",
            hasLeafIcon: true
        )
    ))
}
