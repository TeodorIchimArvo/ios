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
    @StateObject private var debugManager = DebugManager.shared

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                Text("Accounts")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Accounts functionality coming soon")
                    .foregroundStyle(.secondary)
                
                // Debug Controls Section
                if debugManager.shouldShowDebugFeatures {
                    VStack(spacing: 16) {
                        Divider()
                        
                        Text("Debug Features")
                            .font(.headline)
                            .foregroundColor(.orange)
                        
                        // A/B Test Debug Access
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
                        
                        // Test Country Picker
                        NavigationLink(destination: TestCountryPickerView()) {
                            HStack {
                                Image(systemName: "globe")
                                Text("Test Country Picker")
                            }
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color.primaryOrange)
                            .padding()
                            .background(Color.filterLightGray)
                            .cornerRadius(8)
                        }
                        
                        // Onboarding Test Buttons
                        VStack(spacing: 8) {
                            PrimaryButton(title: "Run SignUp", action: {
                                OnboardingManager.shared.startOnboarding(flow: .signUp)
                            })
                            PrimaryButton(title: "Run LogIn", action: {
                                OnboardingManager.shared.startOnboarding(flow: .logIn)
                            })
                        }
                    }
                    .padding()
                    .background(Color.filterLightGray.opacity(0.3))
                    .cornerRadius(12)
                } else {
                    // Regular onboarding buttons (always visible)
                    VStack(spacing: 8) {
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
                }
            }
            .navigationTitle(•"accounts_tab")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if debugManager.isDebugModeEnabled {
                        Button(action: {
                            debugManager.toggleDebugControls()
                        }) {
                            Image(systemName: debugManager.showDebugControls ? "eye.slash" : "eye")
                                .foregroundColor(.orange)
                        }
                    }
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
