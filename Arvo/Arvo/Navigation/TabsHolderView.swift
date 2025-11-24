//
//  TabsHolderView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI
import DesignSystem

struct TabsHolderView: View {
    
    @StateObject private var onboardingManager = OnboardingManager.shared
    @State private var selectedTab: AppTab = .properties
    @State private var propertiesNavigationStack: [PropertiesNavigation] = []
    @State private var walletNavigationStack: [WalletNavigation] = []
    @State private var portfolioNavigationStack: [PortfolioNavigation] = []
    @State private var accountNavigationStack: [AccountNavigation] = []
    @State private var rewardsNavigationStack: [RewardsNavigation] = []
    
    var body: some View {
        TabView(selection: $selectedTab) {
            PropertiesView(path: $propertiesNavigationStack, generalSelectedTab: $selectedTab)
                .tabItem {
                    TabLabel(tab: .properties)
                }
                .tag(AppTab.properties)
            WalletView(path: $walletNavigationStack)
                .tabItem {
                    TabLabel(tab: .wallet)
                }
                .tag(AppTab.wallet)
            PortfolioView(path: $portfolioNavigationStack, generalSelectedTab: $selectedTab)
                .tabItem {
                    TabLabel(tab: .portfolio)
                }
                .tag(AppTab.portfolio)
            RewardsView(path: $rewardsNavigationStack)
                .tabItem {
                    TabLabel(tab: .rewards)
                }
                .tag(AppTab.rewards)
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
        .fullScreenCover(isPresented: $onboardingManager.isOnboardingPresented) {
            OnboardingView(
                configuration: onboardingManager.getConfiguration(
                    for: onboardingManager.currentFlow
                )
            )
        }
    }
}

