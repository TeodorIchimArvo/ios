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
    @State private var notificationsEnabled = true
    @State private var selectedCurrency = "AED"

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                // Fixed Header Section
                headerView
                
                // Scrollable Content
                ScrollView {
                    VStack(spacing: 0) {
                        // User Information Card
                        userInfoCard
                            .padding(.horizontal, 16)
                            .padding(.top, 24)
                        
                        // Settings Section
                        settingsSection
                            .padding(.horizontal, 16)
                            .padding(.top, 32)
                        
                        // Contact Us Section
                        contactUsSection
                            .padding(.horizontal, 16)
                            .padding(.top, 32)
                        
                        // Logout Button
                        logoutButton
                            .padding(.horizontal, 16)
                            .padding(.top, 32)
                        
                        // Development Section
                        if debugManager.shouldShowDebugFeatures {
                            developmentSection
                                .padding(.horizontal, 16)
                                .padding(.top, 32)
                        }
                        
                        Spacer(minLength: 100) // Space for tab bar
                    }
                }
            }
            .background(Color(hex: "#F4F4F1")) // Light beige background
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if debugManager.isDebugModeEnabled {
                        Button(action: {
                            debugManager.toggleDebugControls()
                        }) {
                            Image(systemName: debugManager.showDebugControls ? "eye.slash" : "eye")
                                .foregroundColor(.primaryOrange)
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
            .navigationDestination(for: AccountNavigation.self) { destination in
                switch destination {
                case .testCountryPicker:
                    TestCountryPickerView()
                default:
                    EmptyView()
                }
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            Text("Account")
                .font(.blinkerBold(size: 24))
                .foregroundColor(Color(hex: "#252322"))
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    // MARK: - User Information Card
    private var userInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    // Username
                    Text(authService.displayName ?? "Username")
                        .font(.blinkerBold(size: 18))
                        .foregroundColor(.black)
                    
                    // Email
                    Text(authService.currentUser?.email ?? "login@gmail.com")
                        .font(.blinker(size: 14))
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
            
            // Join Date
            HStack(spacing: 0) {
                if let createdAt = authService.currentUser?.createdAt {
                  Text("Joined \(formatDate(createdAt))")
                    .font(.blinker(size: 12))
                    .foregroundColor(.gray)
                }

                Spacer()

                // Delete Account Button
                Button(action: {
                    showingDeleteAccountAlert = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                            .font(.blinker(size: 14))
                        Text("Delete Account")
                            .font(.blinkerSemiBold(size: 14))
                    }
                    .foregroundColor(Color(red: 0.6, green: 0.4, blue: 0.3)) // Reddish-brown color
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.filterBorderGray, lineWidth: 1)
        }
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.blinkerBold(size: 18))
                .foregroundColor(.buttonDarkGray)
            
            VStack(spacing: 12) {
                // Currency Option
                settingsRow(
                    icon: Image(systemName: "wallet.fill"),
                    title: "Currency",
                    trailing: {
                        HStack(spacing: 4) {
                            Text(selectedCurrency)
                                .font(.blinker(size: 14))
                                .foregroundColor(.black)
                            Image(systemName: "chevron.right")
                                .font(.blinker(size: 12))
                                .foregroundColor(.gray)
                        }
                    },
                    action: {
                        // Navigate to currency selection
                    }
                )
                
                // Notifications Option
                Button(action: {}) {
                    HStack(spacing: 12) {
                        Image(systemName: "bell.fill")
                            .font(.blinker(size: 16))
                            .foregroundColor(.black)
                            .frame(width: 20, height: 20)
                        
                        Text("Notifications")
                            .font(.blinker(size: 14))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Toggle("", isOn: $notificationsEnabled)
                            .tint(.primaryOrange)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
                }
                
                // Blog and FAQ Option
                settingsRow(
                    icon: Image(systemName: "bubble.left.and.bubble.right.fill"),
                    title: "Blog and FAQ",
                    trailing: {
                        Image(systemName: "arrow.up.right.square")
                            .font(.blinker(size: 14))
                            .foregroundColor(.gray)
                    },
                    action: {
                        // Open blog/FAQ
                    }
                )
            }
        }
    }
    
    // MARK: - Contact Us Section
    private var contactUsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Contact Us")
                .font(.blinkerBold(size: 18))
                .foregroundColor(.buttonDarkGray)
            
            VStack(spacing: 12) {
                // WhatsApp Option
                contactRow(
                    icon: Image(systemName: "message.fill"),
                    title: "Chat on Whats App",
                    iconColor: .green,
                    action: {
                        // Open WhatsApp
                    }
                )
                
                // Email Option
                contactRow(
                    icon: Image(systemName: "envelope.fill"),
                    title: "Send an Email",
                    iconColor: .gray,
                    action: {
                        // Open email
                    }
                )
            }
        }
    }
    
    // MARK: - Logout Button
    private var logoutButton: some View {
        Button(action: {
            showingLogoutAlert = true
        }) {
            HStack(spacing: 8) {
                Image(systemName: "power")
                    .font(.blinker(size: 16))
                Text("Logout")
                    .font(.blinkerSemiBold(size: 16))
            }
            .foregroundColor(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
        }
    }
    
    // MARK: - Development Section
    private var developmentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Development")
                .font(.blinkerBold(size: 18))
                .foregroundColor(.buttonDarkGray)
            
            VStack(spacing: 12) {
                // Test Country Picker
                developmentRow(
                    icon: Image(systemName: "globe"),
                    title: "Test Country Picker",
                    action: {
                        path.append(.testCountryPicker)
                    }
                )
                
                // Confetti Demo
                developmentRow(
                    icon: Image(systemName: "sparkles"),
                    title: "Trigger Confetti",
                    action: {
                        triggerConfetti()
                    }
                )
                
                // Onboarding Test Buttons
                developmentRow(
                    icon: Image(systemName: "person.badge.plus"),
                    title: "Run SignUp",
                    action: {
                        OnboardingManager.shared.startOnboarding(flow: .signUp)
                    }
                )
                
                developmentRow(
                    icon: Image(systemName: "person.fill.checkmark"),
                    title: "Run LogIn",
                    action: {
                        OnboardingManager.shared.startOnboarding(flow: .logIn)
                    }
                )
                
                developmentRow(
                    icon: Image(systemName: "key.fill"),
                    title: "Run ForgotPassword",
                    action: {
                        OnboardingManager.shared.startOnboarding(flow: .forgotPassword)
                    }
                )
                
                // Clear All Data
                developmentRow(
                    icon: Image(systemName: "trash.fill"),
                    title: "Clear All Data (Debug)",
                    action: {
                        OnboardingManager.shared.clearAllData()
                    }
                )
            }
        }
    }
    
    // MARK: - Helper Views
    private func settingsRow<Content: View>(
        icon: Image,
        title: String,
        @ViewBuilder trailing: () -> Content,
        action: (() -> Void)?
    ) -> some View {
        Button(action: action ?? {}) {
            HStack(spacing: 12) {
                icon
                    .font(.blinker(size: 16))
                    .foregroundColor(.black)
                    .frame(width: 20, height: 20)
                
                Text(title)
                    .font(.blinker(size: 14))
                    .foregroundColor(.black)
                
                Spacer()
                
                trailing()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
        }
        .disabled(action == nil)
    }
    
    private func contactRow(
        icon: Image,
        title: String,
        iconColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                icon
                    .font(.blinker(size: 16))
                    .foregroundColor(iconColor)
                    .frame(width: 20, height: 20)
                
                Text(title)
                    .font(.blinker(size: 14))
                    .foregroundColor(.black)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)
            .cornerRadius(8)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }
    
    private func developmentRow(
        icon: Image,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                icon
                    .font(.blinker(size: 16))
                    .foregroundColor(.primaryOrange)
                    .frame(width: 20, height: 20)
                
                Text(title)
                    .font(.blinker(size: 14))
                    .foregroundColor(.black)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
        }
    }
    
    // MARK: - Helper Methods
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private func triggerConfetti() {
        ConfettiManager.shared.triggerConfetti(particleCount: 75, duration: 4.0)
    }
    
    private func performLogout() async {
        isLoggingOut = true
        
        print("🚪 Starting logout process...")
        
        // Switch to properties tab before logout so it's visible behind onboarding
        generalSelectedTab = .properties
        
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
