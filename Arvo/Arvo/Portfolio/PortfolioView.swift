//
//  PortfolioView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct PortfolioView: View {
    @Binding var path: [PortfolioNavigation]
    @Binding var generalSelectedTab: AppTab

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                ButtonComponent()
                
                Button(action: {
                    generalSelectedTab = .properties
                    // here we can keep all children in the same state, or simply clean up using:
                    // path = []
                }) {
                    Text("Redirect user the Properties screen")
                        .foregroundStyle(.blue)
                }
                .buttonStyle(.plain)
            }
            .navigationTitle(•"portfolio_tab")
//            .navigationDestination(for: PropertiesNavigation.self) { destination in
//                switch destination {
//                case .propertyDetails(let propertyId):
//                    PropertyDetailView(propertyCard: PropertyCardModel)
//                }
//            }
            .refreshable {
                // here trigger some pull down to refresh from view model
                print("here trigger some pull down to refresh from view model")
            }
            .onAppear {
                Task {
                    // here some API call trigger from Networking package
                    print("here some API call trigger from Networking package")
                }
            }
        }
    }
}
