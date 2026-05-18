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
    @State private var showingDeleteAccountSheet = false
    @State private var isDeletingAccount = false
    @State private var notificationsEnabled = true
    @State private var selectedCurrency = "AED"
    @State private var kycStatus: KYCStatus?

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
                            .padding(.horizontal, 12)
                            .padding(.top, 12)

                        // KYC Verification Card — hidden once `kycStatus == .verified`
                        if kycStatus != .verified {
                            kycVerificationCard
                                .padding(.horizontal, 12)
                                .padding(.top, 12)
                        }

                        // Settings Section
                        settingsSection
                            .padding(.horizontal, 12)
                            .padding(.top, 24)
                        
                        // Contact Us Section
                        contactUsSection
                            .padding(.horizontal, 12)
                            .padding(.top, 24)
                        
                        // Development Section
                        if debugManager.shouldShowDebugFeatures {
                            developmentSection
                                .padding(.horizontal, 12)
                                .padding(.top, 24)
                        }
                        
                        Spacer(minLength: 120) // Space for tab bar + logout button
                    }
                }
                
                // Logout Button - Fixed at bottom
                logoutButton
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
                    .background(Color.uiBackground)
            }
            .background(Color.uiBackground) // Light beige background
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
                // Load saved notification preference
                notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
                if UserDefaults.standard.object(forKey: "notificationsEnabled") == nil {
                    notificationsEnabled = true
                }
                // Load saved currency preference
                if let savedCurrency = UserDefaults.standard.string(forKey: "selectedCurrency") {
                    selectedCurrency = savedCurrency
                }
                
                Task {
                    await loadKycStatus()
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
            .sheet(isPresented: $showingDeleteAccountSheet) {
                AccountDeleteSheet(
                    onDelete: {
                        Task {
                            await performDeleteAccount()
                        }
                    },
                    onDismiss: {
                        showingDeleteAccountSheet = false
                    },
                    onGoToWallet: {
                        showingDeleteAccountSheet = false
                        generalSelectedTab = .wallet
                    },
                    canDeleteAccount: true // Set to false when user has active investments
                )
                .presentationDetents([.height(308)])
                .presentationDragIndicator(.visible)
            }
            .navigationDestination(for: AccountNavigation.self) { destination in
                switch destination {
                case .testCountryPicker:
                    TestCountryPickerView()
                case .currencySelection:
                    CurrencySelectionView(selectedCurrency: $selectedCurrency)
                case .kycSettings:
                    KycSettingsView()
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
                .foregroundColor(Color.textVeryDarkGray)

            Spacer()
        }
        .padding(.horizontal, 12)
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
                        .foregroundColor(Color.textVeryDarkGray)

                    // Email
                    Text(authService.currentUser?.email ?? "login@gmail.com")
                        .font(.blinker(size: 14))
                        .foregroundColor(Color.outline1)
                }
                
                Spacer()
            }
            
            // Join Date and Delete Account
            HStack(spacing: 0) {
                if let createdAt = authService.currentUser?.createdAt {
                    Text("Joined \(formatDate(createdAt))")
                        .font(.blinker(size: 12))
                        .foregroundColor(Color.outline1)
                }

                Spacer()

                // Delete Account Button
                Button(action: {
                    showingDeleteAccountSheet = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                        Text("Delete Account")
                            .font(.blinkerSemiBold(size: 14))
                    }
                    .foregroundColor(Color.destructiveBurgundy)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        }
    }
    
    // MARK: - KYC Verification Card
    private var kycVerificationCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Looks like your Account is Not Verified yet")
                    .font(.blinkerSemiBold(size: 16))
                    .tracking(-0.16)
                    .foregroundColor(KYCColors.sand2)

                Text("DFSA regulations require us to verify your identity and address before you are able to invest on Arvo")
                    .font(.blinker(size: 14))
                    .tracking(-0.14)
                    .foregroundColor(KYCColors.sand4)
                    .lineSpacing(0)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(alignment: .center, spacing: 12) {
                Button(action: {
                    OnboardingManager.shared.startOnboarding(flow: .verification)
                }) {
                    Text("Get Verified")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(Color.primaryOrange)
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 14, weight: .regular))
                    Text("5 min")
                        .font(.blinkerSemiBold(size: 14))
                }
                .foregroundColor(KYCColors.sand2)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(KYCColors.cardFillMedium)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        }
    }

    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Settings")
                .font(.blinkerBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)
                .padding(.leading, 4)
            
            VStack(spacing: 8) {
                // Currency Option
                settingsRow(
                    icon: currencyIcon,
                    title: "Currency",
                    trailing: {
                        HStack(spacing: 4) {
                            Text(selectedCurrency)
                                .font(.blinker(size: 14))
                                .foregroundColor(Color.sand5)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color.outline1)
                        }
                    },
                    action: {
                        path.append(.currencySelection)
                    }
                )
                
                // Notifications Option
                settingsRowWithToggle(
                    icon: notificationIcon,
                    title: "Notifications",
                    isOn: Binding(
                        get: { notificationsEnabled },
                        set: { newValue in
                            notificationsEnabled = newValue
                            UserDefaults.standard.set(newValue, forKey: "notificationsEnabled")
                        }
                    )
                )
                
                // Blog and FAQ Option
                settingsRow(
                    icon: blogIcon,
                    title: "Blog and FAQ",
                    trailing: {
                        externalLinkIcon
                    },
                    action: {
                        // Open blog/FAQ
                        if let url = URL(string: "https://arvo.co/blog") {
                            UIApplication.shared.open(url)
                        }
                    }
                )
            }
        }
    }
    
    // MARK: - Contact Us Section
    private var contactUsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contact Us")
                .font(.blinkerBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)
                .padding(.leading, 4)
            
            VStack(spacing: 8) {
                // WhatsApp Option
                contactRow(
                    icon: whatsAppIcon,
                    title: "Chat on Whats App",
                    action: {
                        // Open WhatsApp
                        if let url = URL(string: "https://wa.me/971501234567") {
                            UIApplication.shared.open(url)
                        }
                    }
                )
                
                // Email Option
                contactRow(
                    icon: emailIcon,
                    title: "Send an Email",
                    action: {
                        // Open email
                        if let url = URL(string: "mailto:support@arvo.co") {
                            UIApplication.shared.open(url)
                        }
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
                // Power icon
                Image(systemName: "power")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.textVeryDarkGray)

                Text("Logout")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color.textVeryDark)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            }
        }
    }
    
    // MARK: - Development Section
    private var developmentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Development")
                .font(.blinkerBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)
                .padding(.leading, 4)
            
            VStack(spacing: 8) {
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
                        OnboardingManager.shared.startOnboarding(flow: .unified)
                    }
                )
                
                developmentRow(
                    icon: Image(systemName: "person.fill.checkmark"),
                    title: "Run LogIn",
                    action: {
                        OnboardingManager.shared.startOnboarding(flow: .unified)
                    }
                )
                
                developmentRow(
                    icon: Image(systemName: "key.fill"),
                    title: "Run ForgotPassword",
                    action: {
                        OnboardingManager.shared.startOnboarding(flow: .forgotPassword)
                    }
                )
                
                // KYC Settings (debug-only)
                developmentRow(
                    icon: Image(systemName: "checkmark.shield.fill"),
                    title: "KYC Settings",
                    action: {
                        path.append(.kycSettings)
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
    
    // MARK: - Icon Views
    private var currencyIcon: some View {
        iconBox {
            Image(systemName: "dollarsign.circle")
                .font(.system(size: 16))
                .foregroundColor(Color.darkGray)
        }
    }
    
    private var notificationIcon: some View {
        iconBox {
            Image(systemName: "bell")
                .font(.system(size: 16))
                .foregroundColor(Color.darkGray)
        }
    }
    
    private var blogIcon: some View {
        iconBox {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 14))
                .foregroundColor(Color.darkGray)
        }
    }
    
    private var whatsAppIcon: some View {
        iconBox {
            // WhatsApp-style icon
            Image(systemName: "message.fill")
                .font(.system(size: 16))
                .foregroundColor(Color.whatsAppGreen)
        }
    }
    
    private var emailIcon: some View {
        iconBox {
            Image(systemName: "envelope")
                .font(.system(size: 16))
                .foregroundColor(Color.darkGray)
        }
    }
    
    private var externalLinkIcon: some View {
        Image(systemName: "arrow.up.right.square")
            .font(.system(size: 14))
            .foregroundColor(Color.outline1)
    }
    
    private func iconBox<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(width: 31, height: 31)
            .background(Color.cardFillMedium)
            .cornerRadius(6)
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.sand8, lineWidth: 1)
            }
    }
    
    // MARK: - Helper Views
    private func settingsRow<Content: View>(
        icon: some View,
        title: String,
        @ViewBuilder trailing: () -> Content,
        action: (() -> Void)?
    ) -> some View {
        Button(action: action ?? {}) {
            HStack(spacing: 12) {
                icon
                
                Text(title)
                    .font(.blinker(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
                
                Spacer()
                
                trailing()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(8)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            }
        }
        .disabled(action == nil)
    }
    
    private func settingsRowWithToggle(
        icon: some View,
        title: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            icon
            
                Text(title)
                    .font(.blinker(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
            
            Spacer()
            
            // Custom toggle with orange color
            Toggle("", isOn: isOn)
                .tint(Color.selectionOrange)
                .labelsHidden()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(8)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            }
    }
    
    private func contactRow(
        icon: some View,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                icon
                
                Text(title)
                    .font(.blinker(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(8)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            }
        }
    }
    
    private func developmentRow(
        icon: Image,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                iconBox {
                    icon
                        .font(.system(size: 16))
                        .foregroundColor(.primaryOrange)
                }
                
                Text(title)
                    .font(.blinker(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(8)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            }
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

    private func loadKycStatus() async {
        guard let userId = authService.currentUser?.id else { return }
        do {
            let profile = try await DatabaseService.shared.fetchProfile(userId: userId)
            await MainActor.run { kycStatus = profile?.kycStatus }
        } catch {
            print("⚠️ AccountView: failed to load KYC status — \(error.localizedDescription)")
        }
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
        showingDeleteAccountSheet = false
        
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

// MARK: - Currency Selection View (Fullscreen)
struct CurrencySelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCurrency: String
    
    private let currencies = ["AED", "USD", "EUR"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Currency Options
            VStack(spacing: 12) {
                ForEach(currencies, id: \.self) { currency in
                    CurrencyOptionRow(
                        currency: currency,
                        isDefault: currency == "AED",
                        isSelected: selectedCurrency == currency,
                        onSelect: {
                            selectedCurrency = currency
                            UserDefaults.standard.set(currency, forKey: "selectedCurrency")
                        }
                    )
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            
            // About Currencies Info Box
            VStack(alignment: .leading, spacing: 12) {
                // Info icon row
                HStack(spacing: 8) {
                    Text("About Currencies")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(Color.textDarkBrownGray)

                    Image(systemName: "info.circle")
                        .font(.system(size: 14))
                        .foregroundColor(Color.outline1)
                }

                VStack(alignment: .leading, spacing: 8) {
                    currencyInfoBullet("Funds are held in AED.")
                    currencyInfoBullet("Currency conversions are approximations.")
                    currencyInfoBullet("All properties are priced, bought and sold in AED.")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.white)
            .cornerRadius(8)
            .padding(.horizontal, 12)
            .padding(.top, 24)
            
            Spacer()
        }
        .background(Color.uiBackground)
        .navigationTitle("Choose Currency")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .font(.blinker(size: 16))
                    }
                    .foregroundColor(Color.textVeryDarkGray)
                }
            }
        }
    }

    private func currencyInfoBullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color.primaryOrange)
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            Text(text)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textVeryDarkGray)
        }
    }
}

struct CurrencyOptionRow: View {
    let currency: String
    let isDefault: Bool
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Selection indicator (orange dot)
                Circle()
                    .fill(isSelected ? Color.selectionOrange : Color.clear)
                    .frame(width: 6, height: 6)
                
                Text(currency)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color.textDarkBrown)

                if isDefault {
                    Text("Default")
                        .font(.blinker(size: 14))
                        .foregroundColor(Color.outline1)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.cardFillMedium)
            .cornerRadius(12)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            }
        }
    }
}

// MARK: - Account Delete Sheet
struct AccountDeleteSheet: View {
    let onDelete: () -> Void
    let onDismiss: () -> Void
    var onGoToWallet: () -> Void = {}

    // For now, we assume user can always delete account (no backend to check portfolio)
    // Set to false to show the "has active investment" state
    var canDeleteAccount: Bool = true
    
    var body: some View {
        VStack(spacing: 0) {
            // Header - 62px height area
            HStack(alignment: .center) {
                Text("Delete Account")
                    .font(.blinkerBold(size: 28))
                    .foregroundColor(Color.textVeryDarkGray)
                
                Spacer()
                
                Button(action: onDismiss) {
                    Circle()
                        .fill(Color.buttonBackgroundLight)
                        .frame(width: 30, height: 30)
                        .overlay {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.iconLightGray)
                        }
                }
            }
            .frame(height: 62)
            .padding(.top, 8)
            .padding(.horizontal, 16)
            
            // Content - starts at y=62, first text at y=91 (29px from content top)
            VStack(alignment: .leading, spacing: 22) {
                if canDeleteAccount {
                    // Can delete - show confirmation
                    Text("Are you sure you want to delete your Arvo account?")
                        .font(.blinker(size: 18))
                        .lineLimit(4)
                        .foregroundColor(Color.textVeryDarkGray)

                    Text("This action cannot be undone")
                        .font(.blinker(size: 18))
                        .foregroundColor(Color.textVeryDarkGray)
                } else {
                    // Has active investment - cannot delete
                    Text("You currently have an active investment.")
                        .font(.blinker(size: 15))
                        .foregroundColor(Color.textVeryDarkGray)
                        .lineSpacing(4)

                    Text("To close your account you need to either sell your shares during an Exit Window or wait for a full Property Exit.")
                        .font(.blinker(size: 15))
                        .lineLimit(4)
                        .foregroundColor(Color.textVeryDarkGray)
                        .lineSpacing(4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 17)
            .padding(.top, 17)
            
            Spacer()
            
            // Buttons
            VStack(spacing: 12) {
                // Delete Button - only shown if can delete
                if canDeleteAccount {
                    Button(action: onDelete) {
                        HStack(spacing: 8) {
                            Image(systemName: "trash")
                                .font(.system(size: 14))
                            Text("Delete Account")
                                .font(.blinkerSemiBold(size: 14))
                        }
                        .foregroundColor(Color.destructiveBurgundy)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.secondaryRed4.opacity(0.5))
                        .cornerRadius(12)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                        }
                    }
                }
                
                // Cancel / Go to Wallet Button
                Button(action: canDeleteAccount ? onDismiss : onGoToWallet) {
                    Text(canDeleteAccount ? "Cancel" : "Go to Wallet")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundColor(Color.textVeryDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 43)
                        .background(Color.white)
                        .cornerRadius(8)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.mortar3, lineWidth: 1)
                        }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color.uiBackground.ignoresSafeArea())
    }
}
