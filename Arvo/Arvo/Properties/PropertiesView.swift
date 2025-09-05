//
//  PropertiesView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct PropertiesView: View {
    @Binding var path: [PropertiesNavigation]
    
    var body: some View {
        NavigationStack(path: $path) {
            Button(action: { path.append(.propertyDetails(propertyId: "17")) }) {
                Text("Show property detail")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
            .navigationTitle(•"properties_tab")
            .navigationDestination(for: PropertiesNavigation.self) { destination in
                switch destination {
                case .propertyDetails(let propertyId):
                    PropertyDetailView(propertyId: propertyId)
                }
            }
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
