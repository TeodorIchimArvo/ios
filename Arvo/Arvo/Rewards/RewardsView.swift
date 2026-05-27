//
//  RewardsView.swift
//  Arvo
//
//  Top-level rewards screen. Composes header, balance card, referral banner,
//  next-milestone carousel, activity/milestones segmented sections, FAQ and
//  T&C footer. Pure composition; all data flows through `RewardsViewModel`.
//

import DesignSystem
import SwiftUI

struct RewardsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var path: [WalletNavigation]
    @StateObject private var viewModel = RewardsViewModel()
    @ObservedObject private var onboardingManager: OnboardingManager

    @State private var awaitingVerificationResult: Bool = false

    /// `.shared` lives only in this signature default — the type body uses
    /// the injected instance, keeping the dependency explicit/testable.
    /// Matches `WalletView`'s pattern; `viewModel` is intentionally a
    /// `@StateObject` property initializer rather than a parameter default
    /// so its construction stays in SwiftUI's MainActor context (parameter
    /// default expressions are evaluated at the caller's isolation, which
    /// `SWIFT_STRICT_CONCURRENCY = complete` rejects for `@MainActor` types).
    init(
        path: Binding<[WalletNavigation]>,
        onboardingManager: OnboardingManager = .shared
    ) {
        self._path = path
        self._onboardingManager = ObservedObject(wrappedValue: onboardingManager)
    }

    var body: some View {
        VStack(spacing: 0) {
            headerView

            ScrollView {
                VStack(spacing: 16) {
                    RewardsBalanceSection(
                        balance: viewModel.rewardsBalance,
                        isVerified: viewModel.isVerified,
                        onGetVerified: handleGetVerified,
                        onApplyToInvestment: viewModel.tappedApplyToInvestment,
                        onHowToEarn: { viewModel.howToEarnSheetVisible = true }
                    )

                    ReferralCodeBanner(
                        code: viewModel.referralCode?.value,
                        onCopy: { _ in viewModel.handleCopiedReferralCode() }
                    )

                    if viewModel.isVerified && !viewModel.nextMilestones.isEmpty {
                        NextMilestoneCarousel(milestones: viewModel.nextMilestones)
                    }

                    tabPicker
                    contentForActiveTab

                    RewardsFAQSection()

                    termsFooter

                    Spacer(minLength: 60)
                }
                .padding(12)
            }
            .nonCancellingRefreshable { await viewModel.refresh() }
        }
        .background(Color.uiBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task { await viewModel.loadInitial() }
        .onChange(of: onboardingManager.isOnboardingPresented) { _, presented in
            // Refresh once the verification flow we launched from the balance
            // CTA dismisses, so a now-verified user sees their balance/activity
            // without leaving the screen.
            guard !presented, awaitingVerificationResult else { return }
            awaitingVerificationResult = false
            Task { await viewModel.refresh() }
        }
        .resizableSheet(isPresented: $viewModel.howToEarnSheetVisible) {
            HowToEarnSheet(onDismiss: { viewModel.howToEarnSheetVisible = false })
        }
        .overlay(alignment: .bottom) {
            toastOverlay
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.copiedToastVisible)
        .animation(.easeInOut(duration: 0.25), value: viewModel.comingSoonToastVisible)
    }

    // MARK: - Header

    private var headerView: some View {
        ZStack {
            Text(NSLocalizedString("rewards.title", comment: ""))
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(Color.textVeryDarkGray)

            HStack {
                CircledButton(type: .back) {
                    dismiss()
                }
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Tabs

    private var tabPicker: some View {
        Picker("", selection: $viewModel.activeTab) {
            Text(NSLocalizedString("rewards.tabs.activity", comment: ""))
                .tag(RewardsTab.activity)
            Text(NSLocalizedString("rewards.tabs.milestones", comment: ""))
                .tag(RewardsTab.milestones)
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder
    private var contentForActiveTab: some View {
        switch viewModel.activeTab {
        case .activity:
            activitySection
        case .milestones:
            MilestonesGrid(collection: viewModel.milestonesByCategory)
        }
    }

    @ViewBuilder
    private var activitySection: some View {
        if viewModel.isLoadingInitial && viewModel.activity.isEmpty {
            loadingCard
        } else if let errorMessage = viewModel.activityLoadError, viewModel.activity.isEmpty {
            errorCard(errorMessage)
        } else {
            RewardActivityList(
                items: viewModel.activity,
                isLoadingMore: viewModel.isLoadingMoreActivity,
                hasMore: viewModel.hasMoreActivity,
                onLoadMore: { Task { await viewModel.loadNextActivityPage() } }
            )
        }
    }

    // MARK: - State Cards

    private var loadingCard: some View {
        VStack {
            AnimatedLoader(size: 40)
                .padding(.vertical, 60)
        }
        .frame(maxWidth: .infinity)
        .rewardsCard()
    }

    private func errorCard(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text(message.isEmpty
                ? NSLocalizedString("rewards.error.generic", comment: "")
                : message)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
                .multilineTextAlignment(.center)

            PrimaryButton(
                title: NSLocalizedString("rewards.error.retry", comment: ""),
                style: .secondary,
                borderMode: .medium,
                action: {
                    Task { await viewModel.refresh() }
                }
            )
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
        .rewardsCard()
    }

    // MARK: - Terms Footer

    private var termsFooter: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(NSLocalizedString("rewards.terms.title", comment: ""))
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textVeryDarkGray)
                .fixedSize(horizontal: false, vertical: true)
            Text(NSLocalizedString("rewards.terms.link", comment: ""))
                .font(.blinkerSemiBold(size: 12))
                .foregroundColor(Color.primaryOrange)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .rewardsCard(cornerRadius: 12)
    }

    // MARK: - Toast Overlay

    @ViewBuilder
    private var toastOverlay: some View {
        if viewModel.comingSoonToastVisible {
            ComingSoonToast()
                .padding(.bottom, 24)
        } else if viewModel.copiedToastVisible,
                  let code = viewModel.referralCode,
                  !code.value.isEmpty {
            // Defensive: the view-model's `handleCopiedReferralCode()`
            // already early-returns when no code is available, but the view
            // doesn't assume that contract — if the toast ever fires without
            // a code in hand, we render nothing rather than an empty body.
            WalletToast(
                title: NSLocalizedString("rewards.referral.copied", comment: ""),
                message: code.value
            )
        }
    }

    // MARK: - Handlers

    private func handleGetVerified() {
        awaitingVerificationResult = true
        viewModel.tappedGetVerified(via: onboardingManager)
    }
}

// MARK: - Rewards Card

/// White, soft-stroked, rounded container shared by every boxed surface in the
/// rewards screen (loading card, error card, activity rows, empty state).
struct RewardsCard: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .cornerRadius(cornerRadius)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.strokeSoft100, lineWidth: 1)
            }
    }
}

extension View {
    /// Wraps the view in the shared rewards card chrome.
    func rewardsCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(RewardsCard(cornerRadius: cornerRadius))
    }
}
