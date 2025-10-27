//
//  AccountView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import DesignSystem
import SwiftUI
import Networking

struct AccountView: View {
    @Binding var path: [AccountNavigation]
    @Binding var generalSelectedTab: AppTab
    @StateObject private var debugManager = DebugManager.shared
    @EnvironmentObject private var authService: AuthService
    @State private var showingLogoutAlert = false
    @State private var isLoggingOut = false
    @State private var showingDeleteAccountAlert = false
    @State private var isDeletingAccount = false

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                Text("Accounts")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Accounts functionality coming soon")
                    .foregroundStyle(.secondary)
                
                // Logout Section
                VStack(spacing: 16) {
                    Divider()
                    
                    Text("Account Actions")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    PrimaryButton(
                        title: isLoggingOut ? "Signing Out..." : "Sign Out",
                        style: .destructive,
                        state: isLoggingOut ? .disabled : .normal,
                        action: {
                            showingLogoutAlert = true
                        }
                    )
                    
                    PrimaryButton(
                        title: isDeletingAccount ? "Deleting Account..." : "Delete Account",
                        style: .destructive,
                        state: isDeletingAccount ? .disabled : .normal,
                        action: {
                            showingDeleteAccountAlert = true
                        }
                    )
                    
                    // Debug button for testing
                    if debugManager.shouldShowDebugFeatures {
                        PrimaryButton(
                            title: "Clear All Data (Debug)",
                            style: .secondary,
                            action: {
                                OnboardingManager.shared.clearAllData()
                            }
                        )
                    }
                }
                .padding()
                .background(Color.filterLightGray.opacity(0.3))
                .cornerRadius(12)
                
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
                        
                        
                        // Confetti Demo Button
                        PrimaryButton(
                            title: "🎉 Trigger Confetti",
                            style: .secondary,
                            action: {
                                triggerConfetti()
                            }
                        )
                        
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
                        PrimaryButton(
                            title: "🎉 Trigger Confetti",
                            style: .secondary,
                            action: {
                                triggerConfetti()
                            }
                        )
                        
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
            .alert("Sign Out", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    Task {
                        await performLogout()
                    }
                }
            } message: {
                Text("Are you sure you want to sign out? You will need to sign in again to access your account.")
            }
            .alert("Delete Account", isPresented: $showingDeleteAccountAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete Account", role: .destructive) {
                    Task {
                        await performDeleteAccount()
                    }
                }
            } message: {
                Text("Are you sure you want to delete your account? This action cannot be undone. All your data will be permanently removed.")
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func triggerConfetti() {
        ConfettiManager.shared.triggerConfetti(particleCount: 75, duration: 4.0)
    }
    
    private func performLogout() async {
        isLoggingOut = true
        
        print("🚪 Starting logout process...")
        
        do {
            try await authService.signOut()
            print("✅ Logout successful")
            // The app will automatically navigate to onboarding due to the authentication state change
        } catch {
            // Handle logout error - could show an alert or toast
            print("❌ Logout failed: \(error.localizedDescription)")
            isLoggingOut = false
        }
    }
    
    private func performDeleteAccount() async {
        isDeletingAccount = true
        
        print("🗑️ Starting account deletion process...")
        
        do {
            try await authService.deleteAccount()
            print("✅ Account deletion successful")
            // The app will automatically navigate to onboarding due to the authentication state change
        } catch {
            // Handle deletion error - could show an alert or toast
            print("❌ Account deletion failed: \(error.localizedDescription)")
            isDeletingAccount = false
        }
    }
}
