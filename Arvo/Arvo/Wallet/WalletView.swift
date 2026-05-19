//
//  WalletView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct WalletView: View {
    @Binding var path: [WalletNavigation]
    @Binding var generalSelectedTab: AppTab
    @State private var transactionGroups: [TransactionGroup] = []
    @State private var showManageSheet: Bool = false
    @State private var showDepositSheet: Bool = false
    @State private var toastMessage: String?
    @State private var toastDismissTask: Task<Void, Never>?

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                // Fixed Header Section
                headerView
                
                // Scrollable Wallet Content
                ScrollView {
                    VStack(spacing: 0) {
                        walletBalanceCard
                            .padding(.horizontal, 16)
                            .padding(.top, 24)
                        
                        RewardsPointsSectionView(points: "500") {
                            path.append(.rewards)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                        transactionsSection
                            .padding(.horizontal, 16)
                            .padding(.top, 24)
                        
                        Spacer(minLength: 100) // Space for tab bar
                    }
                }
            }
            .background(Color(hex: "#F4F4F1")) // Light beige background
            .navigationBarHidden(true)
            .navigationDestination(for: WalletNavigation.self) { navigation in
                switch navigation {
                case .transactionDetails(let transaction):
                    TransactionDetailsView(transaction: transaction)
                case .choosePaymentMethod:
                    // Reachable only as a fallback; the wallet now presents
                    // ChoosePaymentView via `.resizableSheet` below.
                    EmptyView()
                case .addCard:
                    // Reachable only as a fallback; the wallet handles the
                    // add-card path inside ManageCardsAndBanksSheet (and the
                    // deposit flow inside PaymentMethodSheet) via swap-router.
                    EmptyView()
                case .addBank:
                    EmptyView()
                case .depositFunds:
                    // Reachable only as a fallback; the wallet now presents
                    // DepositFundsView via `.resizableSheet` below.
                    EmptyView()
                case .cart:
                    CartView(
                        generalSelectedTab: $generalSelectedTab,
                        onPopToRoot: { path = [] }
                    )
                case .rewards:
                    RewardsView(path: $path)
                }
            }
        }
        .resizableSheet(
            isPresented: $showManageSheet,
            cornerRadius: 28,
            showsDragIndicator: false,
            backgroundColor: Color.uiBackground
        ) {
            ManageCardsAndBanksSheet(
                repository: WalletRepository.shared,
                onBankSaved: { bankName in
                    showManageSheet = false
                    showSuccessToast("\(bankName.uppercased()) has been added to Arvo Wallet")
                }
            )
        }
        .resizableSheet(
            isPresented: $showDepositSheet,
            cornerRadius: 28,
            showsDragIndicator: false,
            backgroundColor: Color.uiBackground
        ) {
            DepositSheet(
                onDismiss: { showDepositSheet = false },
                onExploreProperties: {
                    showDepositSheet = false
                    generalSelectedTab = .properties
                }
            )
        }
        .overlay(alignment: .bottom) {
            if let toastMessage {
                WalletToast(title: "Success", message: toastMessage)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: toastMessage)
        .task {
            loadSampleTransactions()
            await WalletRepository.shared.loadCards()
        }
    }

    private func showSuccessToast(_ message: String) {
        toastDismissTask?.cancel()
        toastMessage = message
        toastDismissTask = Task {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            toastMessage = nil
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            HStack(spacing: 8) {
                Image.stepIconContainer
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)

                Text("Arvo Wallet")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.sand2)
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                // Bell notification button
                CircledButton(type: .bell, badgeCount: 0) {
                    // Handle bell tap
                }
                
                // Cart notification button
                CircledButton(type: .cart, badgeCount: 0) {
                    path.append(.cart)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    // MARK: - Wallet Balance Card
    private var walletBalanceCard: some View {
        VStack(spacing: 0) {
            VStack(alignment: .center, spacing: 8) {
                Text("Wallet Balance")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.buttonDarkGray)
                    .padding(.bottom, -4)

                CurrencyText.semiBold(value: 10_000, size: 36)
                
                HStack(spacing: 4) {
                    Text("Rewards Balance:")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.buttonDarkGray)
                    CurrencyText.semiBold(value: 42.80, size: 14)
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 20)
            .padding(.bottom, 14)
            
            Divider()
                .overlay {
                    Color(hex: "#827B77").opacity(0.4)
                }
            // Action Buttons
            HStack(spacing: 0) {
                Spacer()
                actionButton(
                    title: "Deposit",
                    iconName: "plus",
                    isPrimary: true
                ) {
                    showDepositSheet = true
                }
                Spacer()
                actionButton(
                    title: "Withdraw",
                    iconName: "arrow.right.square",
                    isPrimary: false
                ) {
                    // Handle withdraw
                }
                Spacer()
                actionButton(
                    title: "Invest",
                    iconName: "cylinder",
                    isPrimary: false
                ) {
                    generalSelectedTab = .properties
                }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 20)
            .padding(.top, 18)
        }
        .background(Color.white)
        .cornerRadius(16)
        //.shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: "#827B77").opacity(0.4), lineWidth: 1)
        }
    }
    
    // MARK: - Action Button
    private func actionButton(
        title: String,
        iconName: String,
        isPrimary: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isPrimary ? Color.primaryOrange : Color(hex: "#FBFBF9"))
                        .frame(width: 48, height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isPrimary ? Color.clear : Color(hex: "#827B77").opacity(0.4), lineWidth: 1)
                        )
                    
                    Image(systemName: iconName)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isPrimary ? .white : .buttonDarkGray)
                }
                
                Text(title)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.sand2)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Transactions Section
    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Transactions Header
            HStack {
                Text("Transactions")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.sand2)
                
                Spacer()
                
                Button(action: {
                    showManageSheet = true
                }) {
                    HStack(spacing: 4) {
                        Text("Manage Debit Cards & Banks")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.sand2)
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.buttonDarkGray)
                    }
                }
            }
            
            // Transaction List
            if transactionGroups.isEmpty {
                // Empty State Card
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .frame(height: 200)
                        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                    
                    Image.walletNoTransactions
                }
            } else {
                // Transaction Groups
                LazyVStack(spacing: 16) {
                    ForEach(transactionGroups) { group in
                        VStack(alignment: .leading, spacing: 12) {
                            // Month Header
                            Text(group.displayName)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.buttonDarkGray)
                                .padding(.horizontal, 4)
                            
                            // Transactions for this month
                            VStack(spacing: 8) {
                                ForEach(group.transactions) { transaction in
                                    Button(action: {
                                        print("Transaction tapped: \(transaction.description)")
                                        path.append(.transactionDetails(transaction: transaction))
                                    }) {
                                        TransactionItemView(transaction: transaction)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Load Sample Data
    private func loadSampleTransactions() {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        
        // Sample property data
        let sampleProperty = Property(
            title: "1 Bed in Canal Front Residences 4, D...",
            imageName: "canal_front_residences",
            investmentAmount: "24000",
            monthlyRent: "500",
            hasLeafIcon: true
        )
        
        // Sample transactions matching the screenshot
        let septemberTransactions = [
            Transaction(
                description: "EMIRATES NBD",
                status: .completed,
                amount: "2000",
                date: formatter.date(from: "Oct 29, 2025") ?? Date(),
                iconType: .deposit,
                transactionId: "463636",
                depositedFrom: "VISA ****5933",
                property: nil
            ),
            Transaction(
                description: "VISA ****5933",
                status: .completed,
                amount: "500",
                date: formatter.date(from: "Sep 29, 2025") ?? Date(),
                iconType: .rentPayment,
                transactionId: "463636",
                depositedFrom: nil,
                property: sampleProperty
            )
        ]
        
        let augustTransactions = [
            Transaction(
                description: "VISA ****5933",
                status: .completed,
                amount: "1200",
                date: formatter.date(from: "Aug 30, 2025") ?? Date(),
                iconType: .withdrawal,
                transactionId: "463638",
                depositedFrom: nil,
                property: nil
            ),
            Transaction(
                description: "VISA ****5933",
                status: .completed,
                amount: "500",
                date: formatter.date(from: "Aug 29, 2025") ?? Date(),
                iconType: .rentPayment,
                transactionId: "463639",
                depositedFrom: nil,
                property: sampleProperty
            )
        ]
        
        transactionGroups = [
            TransactionGroup(month: "September", year: 2025, transactions: septemberTransactions),
            TransactionGroup(month: "August", year: 2025, transactions: augustTransactions)
        ]
    }
}

// MARK: - Transaction Item View
struct TransactionItemView: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(iconBackgroundColor)
                    .frame(width: 44, height: 44)
                
                Image(systemName: iconName)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(iconColor)
            }
            
            // Transaction Details
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.description)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(transaction.status.rawValue)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            // Amount and Date
            VStack(alignment: .trailing, spacing: 2) {
                CurrencyText.semiBold(value: Double(transaction.amount) ?? 0.0, size: 18)
                
                Text(formatDate(transaction.date))
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.black)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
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
            return Color(hex: "#E8F5E8") // Light green
        case .withdrawal:
            return Color(hex: "#FFF4E6") // Light orange
        case .rentPayment:
            return Color(hex: "#F5F5F5") // Light grey
        }
    }
    
    private var iconColor: Color {
        switch transaction.iconType {
        case .deposit:
            return Color(hex: "#4CAF50") // Green
        case .withdrawal:
            return Color(hex: "#FF9800") // Orange
        case .rentPayment:
            return Color(hex: "#757575") // Grey
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}
