//
//  WalletView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct WalletView: View {
    @Binding var path: [WalletNavigation]
    @Binding var generalSelectedTab: AppTab
    @StateObject private var viewModel = WalletViewModel()
    @ObservedObject private var onboardingManager: OnboardingManager
    /// Injected, not pulled from `@EnvironmentObject`. The earlier env-object
    /// wiring was a leftover from the first iteration of the toast mechanism
    /// where the presenter was meant to flow down from `TabsHolderView` —
    /// but no ancestor actually called `.environmentObject(ToastPresenter…)`,
    /// so the @EnvironmentObject lookup would have trapped the first time
    /// SwiftUI rendered this view. Holding an injected ref keeps the
    /// dependency explicit and avoids the crash.
    @ObservedObject private var toastPresenter: ToastPresenter
    @State private var showManageSheet: Bool = false
    @State private var showDepositSheet: Bool = false
    @State private var awaitingVerificationResult: Bool = false

    /// `.shared` lives only in the signature defaults — the type body uses
    /// the injected instances, keeping the dependencies explicit/testable.
    init(
        path: Binding<[WalletNavigation]>,
        generalSelectedTab: Binding<AppTab>,
        onboardingManager: OnboardingManager = .shared,
        toastPresenter: ToastPresenter = .shared
    ) {
        self._path = path
        self._generalSelectedTab = generalSelectedTab
        self._onboardingManager = ObservedObject(wrappedValue: onboardingManager)
        self._toastPresenter = ObservedObject(wrappedValue: toastPresenter)
    }

    private var isVerified: Bool { viewModel.isVerified }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                headerView

                ScrollView {
                    VStack(spacing: 16) {
                        walletBalanceCard
                        earnRewardsBanner
                        activityHeader
                        activitySection
                        Spacer(minLength: 100)
                    }
                    .padding(12)
                }
                .nonCancellingRefreshable { await viewModel.refresh() }
            }
            .background(Color.uiBackground)
            .navigationBarHidden(true)
            .navigationDestination(for: WalletNavigation.self) { navigation in
                switch navigation {
                case .transactionDetails(let transaction):
                    TransactionDetailsView(transaction: transaction)
                case .choosePaymentMethod:
                    EmptyView()
                case .addCard:
                    EmptyView()
                case .addBank:
                    EmptyView()
                case .depositFunds:
                    EmptyView()
                case .cart:
                    CartView(
                        generalSelectedTab: $generalSelectedTab,
                        onPopToRoot: { path = [] },
                        onCheckoutCompleted: {
                            Task { await viewModel.refresh() }
                        }
                    )
                case .rewards:
                    RewardsView(
                        viewModel: RewardsViewModel(onAction: handleRewardsAction)
                    )
                case .orderInvestmentDetail(let orderId, let investmentId):
                    OrderInvestmentDetailView(orderId: orderId, focusedInvestmentId: investmentId)
                }
            }
        }
        .resizableSheet(
            isPresented: $showManageSheet,
            cornerRadius: 28,
            showsDragIndicator: false,
            backgroundColor: Color.uiBackground
        ) {
            ManageCardsAndBanksSheet(
                repository: WalletRepository.shared,
                onBankSaved: { bankName in
                    showManageSheet = false
                    // No VM for the bank flow, so the view fires the toast.
                    let format = NSLocalizedString("wallet.toast.bankAdded.format", comment: "")
                    toastPresenter.show(.success(
                        title: NSLocalizedString("toast.success.title", comment: ""),
                        message: String(format: format, bankName.uppercased())
                    ))
                },
                onCardSaved: { showManageSheet = false },
                onCardFailed: { showManageSheet = false }
            )
        }
        .resizableSheet(
            isPresented: $showDepositSheet,
            cornerRadius: 28,
            showsDragIndicator: false,
            backgroundColor: Color.uiBackground
        ) {
            DepositSheet(
                onDismiss: { showDepositSheet = false },
                onExploreProperties: {
                    showDepositSheet = false
                    generalSelectedTab = .properties
                },
                onDepositCompleted: {
                    Task { await viewModel.refresh() }
                }
            )
        }
        .task {
            await viewModel.loadInitial()
        }
        .onChange(of: generalSelectedTab) { _, newTab in
            // Re-entering the Wallet tab (e.g. after the post-deposit
            // redirect) reloads so a new deposit shows and any transient
            // load error from before is cleared.
            guard newTab == .wallet else { return }
            Task { await viewModel.refresh() }
        }
        .onChange(of: onboardingManager.isOnboardingPresented) { _, presented in
            // Refresh once the verification flow we launched from the KYC
            // card dismisses, so a now-verified user sees the activity list
            // without having to leave and re-enter the tab.
            guard !presented, awaitingVerificationResult else { return }
            awaitingVerificationResult = false
            Task { await viewModel.refresh() }
        }
    }

    // MARK: - Rewards Navigation

    /// Performs the navigation requested by the Rewards view model. The view
    /// owns the navigation state (`path`, `generalSelectedTab`); the view model
    /// only emits the intent.
    private func handleRewardsAction(_ action: RewardsAction) {
        switch action {
        case .applyToInvestment:
            generalSelectedTab = .properties
        case .selectInvestment(let orderId, let investmentId):
            path.append(.orderInvestmentDetail(orderId: orderId, investmentId: investmentId))
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            HStack(spacing: 8) {
                Image.stepIconContainer
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)

                Text(NSLocalizedString("wallet.title", comment: ""))
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundColor(Color.textVeryDarkGray)
            }

            Spacer()

            HStack(spacing: 12) {
                CircledButton(type: .bell, badgeCount: 0) {}
                CircledButton(type: .cart, badgeCount: 0) {
                    path.append(.cart)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Wallet Balance Card

    private var walletBalanceCard: some View {
        VStack(spacing: 0) {
            VStack(alignment: .center, spacing: 0) {
                Text(NSLocalizedString("wallet.balance.title", comment: ""))
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textDarkBrownGray)

                CurrencyText.semiBold(value: viewModel.balance, size: 36, color: amountColor(viewModel.balance))
                    .frame(height: 44)

                HStack(spacing: 2) {
                    Text(NSLocalizedString("wallet.balance.rewards", comment: ""))
                        .font(.blinker(size: 14))
                        .foregroundColor(Color.textDarkBrownGray)
                    CurrencyText.semiBold(value: viewModel.rewardsBalance, size: 14, color: amountColor(viewModel.rewardsBalance))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.strokeSoft100)
                    .frame(height: 1)
            }

            HStack(spacing: 48) {
                actionButton(
                    title: NSLocalizedString("wallet.action.deposit", comment: ""),
                    systemIcon: "plus",
                    isPrimary: true,
                    isEnabled: isVerified
                ) {
                    showDepositSheet = true
                }
                actionButton(
                    title: NSLocalizedString("wallet.action.withdraw", comment: ""),
                    systemIcon: "arrow.up.forward.square",
                    isPrimary: false,
                    isEnabled: isVerified && viewModel.balance > 0
                ) {}
                actionButton(
                    title: NSLocalizedString("wallet.action.invest", comment: ""),
                    systemIcon: "cylinder.split.1x2",
                    isPrimary: false,
                    isEnabled: true
                ) {
                    generalSelectedTab = .properties
                }
            }
            .padding(12)
        }
        .background(Color.white)
        .cornerRadius(16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.strokeSoft100, lineWidth: 1)
        }
    }

    private func actionButton(
        title: String,
        systemIcon: String,
        isPrimary: Bool,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isPrimary ? Color.primaryOrange : Color.cardBackgroundLight)
                        .frame(width: 44, height: 44)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isPrimary ? Color.clear : Color.strokeSoft200, lineWidth: 1)
                        }

                    Image(systemName: systemIcon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isPrimary ? .white : Color.textVeryDarkGray)
                }

                Text(title)
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textVeryDarkGray)
            }
            .opacity(isEnabled ? 1 : 0.5)
        }
        .disabled(!isEnabled)
    }

    // MARK: - Earn Rewards Banner

    private var earnRewardsBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(NSLocalizedString("wallet.banner.title", comment: ""))
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)

            HStack(spacing: 24) {
                bannerItem(systemIcon: "person.2", title: NSLocalizedString("wallet.banner.referFriends", comment: ""))
                bannerItem(systemIcon: "trophy", title: NSLocalizedString("wallet.banner.achievements", comment: ""))
            }
            .padding(.bottom, 12)

            Button {
                path.append(.rewards)
            } label: {
                HStack(spacing: 4) {
                    Text(NSLocalizedString("wallet.banner.goToRewards", comment: ""))
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(Color.textVeryDarkGray)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.textVeryDarkGray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.cardBackgroundLight)
                .cornerRadius(12)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.strokeSoft200, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.bannerPeach, Color.white],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
        )
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        }
    }

    private func bannerItem(systemIcon: String, title: String) -> some View {
        HStack(spacing: 2) {
            Image(systemName: systemIcon)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Color.textDarkBrownGray)
            Text(title)
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(Color.textDarkBrownGray)
        }
    }

    // MARK: - Activity Header

    private var activityHeader: some View {
        HStack {
            if isVerified {
                Text(NSLocalizedString("wallet.activity.title", comment: ""))
                    .font(.blinkerSemiBold(size: 20))
                    .foregroundColor(Color.textVeryDarkGray)
            }

            Spacer()

            Button {
                showManageSheet = true
            } label: {
                HStack(spacing: 4) {
                    Text(NSLocalizedString("wallet.manageCardsBanks", comment: ""))
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundColor(Color.textVeryDarkGray)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.textVeryDarkGray)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.strokeSoft200, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Activity Section

    @ViewBuilder
    private var activitySection: some View {
        if !isVerified {
            kycCard
        } else if viewModel.isLoadingInitial {
            loadingCard
        } else if let error = viewModel.loadError, viewModel.transactions.isEmpty {
            errorCard(error)
        } else if viewModel.transactions.isEmpty {
            emptyCard
        } else {
            transactionsList
        }
    }

    private var transactionsList: some View {
        LazyVStack(spacing: 10) {
            ForEach(viewModel.transactions) { transaction in
                Button {
                    path.append(.transactionDetails(transaction: transaction))
                } label: {
                    transactionCard(transaction)
                }
                .buttonStyle(.plain)
            }

            if viewModel.isLoadingMore {
                AnimatedLoader(size: 32)
                    .padding(.vertical, 12)
            } else if viewModel.hasMoreTransactions {
                ShowMoreButton(title: NSLocalizedString("wallet.activity.showMore", comment: "")) {
                    Task { await viewModel.loadNextPage() }
                }
            }
        }
    }

    private func transactionCard(_ transaction: Transaction) -> some View {
        let style = transaction.status.badgeStyle
        let chip = transaction.iconType.chipColors
        return WalletTransactionCard(
            iconChipBackground: chip.background,
            iconImage: Image(systemName: iconName(for: transaction.iconType)),
            iconGlyphColor: chip.glyph,
            title: transaction.description,
            amount: Double(transaction.amount) ?? 0,
            dateText: formattedDate(transaction.date),
            badge: TransactionStatusBadge(
                text: transaction.status.displayName,
                backgroundColor: style.background,
                textColor: style.text,
                dotColor: style.dot,
                showsBorder: needsBadgeBorder(transaction.status),
                borderColor: Color.strokeSoft100
            )
        )
    }

    private func iconName(for type: TransactionType) -> String {
        switch type.visualCategory {
        case .inflow: return "arrow.down.left"
        case .outflow: return "arrow.up.right"
        case .investment: return "chart.pie.fill"
        }
    }

    private func needsBadgeBorder(_ status: TransactionStatus) -> Bool {
        switch status {
        case .pending, .completed: return false
        default: return true
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }

    // MARK: - Activity States

    private var loadingCard: some View {
        cardContainer {
            AnimatedLoader(size: 40)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
        }
    }

    private func errorCard(_ message: String) -> some View {
        cardContainer {
            VStack(spacing: 12) {
                Text(NSLocalizedString("wallet.error.load", comment: ""))
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textDarkBrownGray)
                    .multilineTextAlignment(.center)

                Button {
                    Task { await viewModel.refresh() }
                } label: {
                    Text(NSLocalizedString("wallet.error.retry", comment: ""))
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(Color.textVeryDarkGray)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.strokeSoft200, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 40)
            .frame(maxWidth: .infinity)
        }
    }

    private var emptyCard: some View {
        WalletPlaceholderCard(
            title: NSLocalizedString("wallet.empty.title", comment: ""),
            message: NSLocalizedString("wallet.empty.subtitle", comment: ""),
            actionTitle: NSLocalizedString("wallet.action.deposit", comment: ""),
            isPrimaryAction: false,
            action: { showDepositSheet = true }
        )
    }

    private var kycCard: some View {
        WalletPlaceholderCard(
            title: "Looks like your Account is Not Verified yet",
            message: "DFSA regulations require us to verify your identity and address before you are able to invest on Arvo",
            actionTitle: "Get Verified",
            isPrimaryAction: true,
            action: {
                awaitingVerificationResult = true
                onboardingManager.startOnboarding(flow: .verification)
            }
        )
    }

    private func amountColor(_ value: Double) -> Color {
        value > 0 ? Color.textVeryDarkGray : Color.cardOutline
    }

    private func cardContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .background(Color.white)
            .cornerRadius(16)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.strokeSoft100, lineWidth: 1)
            }
    }

    // MARK: - Helpers

}
