//
//  TabsHolderView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI
import DesignSystem

struct TabsHolderView: View {
    
    @State private var selectedTab: AppTab = .properties
    @State private var propertiesNavigationStack: [PropertiesNavigation] = []
    @State private var walletNavigationStack: [WalletNavigation] = []
    @State private var portfolioNavigationStack: [PortfolioNavigation] = []
    @State private var rewardsNavigationStack: [RewardsNavigation] = []
    
    var body: some View {
        TabView(selection: tabSelection()) {
            PropertiesView(path: $propertiesNavigationStack)
                .tabItem {
                    TabLabel(tab: .properties)
                }
                .tabTag(.properties)
            WalletView(path: $walletNavigationStack)
                .tabItem {
                    TabLabel(tab: .wallet)
                }
                .tabTag(.wallet)
            PortfolioView(path: $portfolioNavigationStack, generalSelectedTab: $selectedTab)
                .tabItem {
                    TabLabel(tab: .portfolio)
                }
                .tabTag(.portfolio)
            RewardsView(path: $rewardsNavigationStack)
                .tabItem {
                    TabLabel(tab: .rewards)
                }
                .tabTag(.rewards)
        }
    }
}

extension TabsHolderView {
    private func tabSelection() -> Binding<AppTab> {
        Binding { //this is the get block
            self.selectedTab
        } set: { tappedTab in
            if tappedTab == self.selectedTab {
                //User tapped on the tab twice == Pop to root view (remove if not needed)
                propertiesNavigationStack = []
            }
            //Set the tab to the tabbed tab
            self.selectedTab = tappedTab
        }
    }
}
