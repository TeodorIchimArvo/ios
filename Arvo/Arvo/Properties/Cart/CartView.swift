//
//  CartView.swift
//  Arvo
//
//  Created by Farid Shabonov on 20.01.2025.
//

import DesignSystem
import CommonDomain
import PaymentsDomain
import SwiftUI

struct CartView: View {
    @Binding var generalSelectedTab: AppTab
    let onPopToRoot: () -> Void
    /// Fired once the checkout actually completes (a transaction was
    /// created) — not on cancel/dismiss. Defaulted so existing call sites
    /// that don't care stay source-compatible.
    var onCheckoutCompleted: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @StateObject private var cartManager = CartManager.shared
    @State private var showClearAllConfirmation = false
    @State private var showCheckoutSheet = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content
            if cartManager.items.isEmpty {
                // Empty state
                VStack(spacing: 16) {
                    Image(systemName: "cart")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.gray.opacity(0.5))

                    Text("Your cart is empty")
                        .font(.blinkerSemiBold(size: 18))
                        .foregroundStyle(Color.black)

                    Text("Add properties to your cart to get started")
                        .font(.blinker(size: 14))
                        .foregroundStyle(Color.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    #if DEBUG
                    Button(action: { cartManager.loadMockData() }) {
                        Text("Load Sample Items")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.primaryOrange)
                            .cornerRadius(10)
                    }
                    .padding(.top, 8)
                    #endif
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        // Cart items
                        ForEach(cartManager.items) { item in
                            CartItemCard(
                                propertyName: item.propertyName,
                                propertyImageURL: item.propertyImageURL,
                                propertyImageName: item.propertyImageName,
                                annualIncome: item.annualIncome,
                                bricksPoints: item.bricksPoints,
                                investmentAmount: item.investmentAmount,
                                investmentStrategy: item.investmentStrategy,
                                onDelete: {
                                    cartManager.removeItem(item)
                                },
                                onDecrementInvestment: {
                                    if item.investmentAmount >= 100 {
                                        cartManager.updateInvestmentAmount(
                                            for: item.id,
                                            newAmount: item.investmentAmount - 100
                                        )
                                    }
                                },
                                onIncrementInvestment: {
                                    cartManager.updateInvestmentAmount(
                                        for: item.id,
                                        newAmount: item.investmentAmount + 100
                                    )
                                }
                            )
                        }

                        // Bottom spacing for fixed footer
                        Color.clear
                            .frame(height: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }

            // Fixed checkout footer
            if !cartManager.items.isEmpty {
                checkoutFooter
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Text("My Cart")
                        .font(.blinkerSemiBold(size: 18))
                        .foregroundStyle(Color.black)

                    // Badge with count - gray pill shape
                    Text("\(cartManager.itemCount)")
                        .font(.blinkerSemiBold(size: 12))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.gray)
                        .cornerRadius(12)
                }
            }

            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Color.black)
                }
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 12) {
                    Text("All")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.black)

                    Button(action: {
                        showClearAllConfirmation = true
                    }) {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color.black)
                    }
                }
            }
        }
        .alert("Clear All Items?", isPresented: $showClearAllConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Clear All", role: .destructive) {
                cartManager.clearCart()
            }
        } message: {
            Text("Are you sure you want to remove all items from your cart?")
        }
        .resizableSheet(
            isPresented: $showCheckoutSheet,
            cornerRadius: 28,
            showsDragIndicator: false,
            backgroundColor: Color.uiBackground
        ) {
            CheckoutSheet(
                cartTotal: cartTotalAmount,
                onDismiss: { showCheckoutSheet = false },
                onCheckoutCompleted: {
                    cartManager.clearCart()
                    onCheckoutCompleted()
                },
                onViewPortfolio: {
                    showCheckoutSheet = false
                    onPopToRoot()
                    generalSelectedTab = .portfolio
                }
            )
        }
    }

    /// CartItem.investmentAmount is in major AED units (whole-dirham increments).
    /// Convert to minor units (fils) at this boundary so the rest of the
    /// payment stack stays integer.
    ///
    /// `Double * 100 → Int64` is safe for realistic cart sizes (Int64 fils
    /// overflows only past ~9.2e16 AED, far beyond any real basket) and the
    /// inputs are whole-dirham, so the `* 100` introduces no fractional
    /// rounding error.
    private var cartTotalAmount: Amount {
        Amount(
            minorUnits: Int64(cartManager.totalInvestment * 100),
            currency: "AED"
        )
    }

    private var checkoutFooter: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Investment")
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.gray)

                CurrencyText.semiBold(
                    value: cartManager.totalInvestment,
                    size: 24,
                    color: .black
                )
            }

            Spacer()

            Button(action: {
                showCheckoutSheet = true
            }) {
                HStack(spacing: 8) {
                    Text("Checkout")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(.white)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(Color.primaryOrange)
                .cornerRadius(12)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: -4)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
