//
//  TabsHolderView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI
import DesignSystem

struct TabsHolderView: View {

    @ObservedObject private var verificationManager = VerificationBannerManager.shared
    /// Observes the shared toast queue. View-models and views call
    /// `ToastPresenter.shared.show(_:)` (or accept a presenter via init and
    /// default to `.shared`); this overlay renders whatever is current.
    @ObservedObject private var toastPresenter = ToastPresenter.shared
    @Binding var selectedTab: AppTab
    @State private var propertiesNavigationStack: [PropertiesNavigation] = []
    @State private var walletNavigationStack: [WalletNavigation] = []
    @State private var portfolioNavigationStack: [PortfolioNavigation] = []
    @State private var accountNavigationStack: [AccountNavigation] = []
    var body: some View {
        TabView(selection: $selectedTab) {
            PropertiesView(path: $propertiesNavigationStack, generalSelectedTab: $selectedTab)
                .tabItem {
                    TabLabel(tab: .properties)
                }
                .tag(AppTab.properties)
            WalletView(path: $walletNavigationStack, generalSelectedTab: $selectedTab)
                .tabItem {
                    TabLabel(tab: .wallet)
                }
                .tag(AppTab.wallet)
            PortfolioView(
                path: $portfolioNavigationStack,
                propertiesPath: $propertiesNavigationStack,
                generalSelectedTab: $selectedTab
            )
                .tabItem {
                    TabLabel(tab: .portfolio)
                }
                .tag(AppTab.portfolio)
            AccountView(path: $accountNavigationStack, generalSelectedTab: $selectedTab)
                .tabItem {
                    TabLabel(tab: .account)
                }
                .tag(AppTab.account)
        }
        .tint(.primaryOrange)
        .onAppear {
            // Configure tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.systemBackground
            
            // Remove shadow/gradient effect
            appearance.shadowColor = nil
            appearance.shadowImage = nil
            
            // Set icon colors
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.buttonDarkGray)
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.primaryOrange)
            
            // Apply to both standard and scroll edge appearances
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
            
            // Legacy appearance for backwards compatibility
            UITabBar.appearance().tintColor = UIColor(Color.primaryOrange)
            UITabBar.appearance().unselectedItemTintColor = UIColor(Color.buttonDarkGray)
        }
        .onChange(of: selectedTab) { oldValue, newValue in
            if newValue == .properties && oldValue == .properties {
                // User tapped on the properties tab twice - pop to root view
                propertiesNavigationStack = []
            }
        }
        // Note: Onboarding/verification flow is handled by AppRootView with blurred background
        // No need for fullScreenCover here as it would create duplicate presentations
        .overlay(alignment: .bottom) {
            if let toastType = verificationManager.activeToast {
                VerificationToastView(
                    type: toastType,
                    onDismiss: { verificationManager.dismissToast() },
                    onAction: {
                        verificationManager.dismissToast()
                        verificationManager.startVerification()
                    }
                )
                .padding(.bottom, 60)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: verificationManager.activeToast != nil)
        // General toast overlay (success / failure / info). Lives outside the
        // KYC-specific overlay above so the two stacks never collide. The
        // KYC banner takes vertical priority via its 60pt bottom offset.
        .toastOverlay(presenter: toastPresenter)
    }
}

