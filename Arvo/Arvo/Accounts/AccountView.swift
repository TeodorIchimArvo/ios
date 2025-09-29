//
//  AccountView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import DesignSystem
import SwiftUI

struct AccountView: View {
    @Binding var path: [AccountNavigation]
    @Binding var generalSelectedTab: AppTab
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                Text("Accounts")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Accounts functionality coming soon")
                    .foregroundStyle(.secondary)
                
                // A/B Test Debug Access (for development)
                NavigationLink(destination: ABTestDebugView()) {
                    HStack {
                        Image(systemName: "flask")
                        Text("A/B Test Debug")
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding()
                    .background(Color.filterLightGray)
                    .cornerRadius(8)
                }

               PrimaryButton(title: "Run SignUp", action: {
                 OnboardingManager.shared.startOnboarding(flow: .signUp)
               })
               PrimaryButton(title: "Run LogIn", action: {
                 OnboardingManager.shared.startOnboarding(flow: .logIn)
               })
                PrimaryButton(title: "Run ForgotPassword", action: {
                  OnboardingManager.shared.startOnboarding(flow: .forgotPassword)
                })
            }
            .navigationTitle(•"account_tab")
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
