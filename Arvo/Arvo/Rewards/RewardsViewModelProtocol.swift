//
//  RewardsViewModelProtocol.swift
//  Arvo
//
//  Read-intent surface the Rewards screen binds against. Concrete
//  implementation is `RewardsViewModel`; the protocol keeps the View
//  testable and decoupled from the composition root.
//

import Foundation
import Networking
import CommonDomain
import RewardsDomain

/// Two-tab segmented control state on the rewards screen.
public enum RewardsTab: String, CaseIterable, Hashable {
    case activity
    case milestones
}

/// A navigation intent emitted by the Rewards view model. The composition root
/// injects a single handler and performs the actual navigation, keeping the
/// view model free of SwiftUI navigation types.
enum RewardsAction {
    /// Send the user to the property list to apply rewards to an investment.
    case applyToInvestment
    /// Open the order/investment detail for a tapped `.investmentApplied` row.
    case selectInvestment(orderId: UUID, investmentId: UUID?)
}

@MainActor
protocol RewardsViewModelProtocol: ObservableObject {
    var rewardsBalance: Amount { get }
    var referralCode: ReferralCode? { get }
    var activity: [RewardActivityViewItem] { get }
    var nextMilestones: [Milestone] { get }
    var milestonesByCategory: MilestoneCollection { get }

    var kycStatus: KYCStatus? { get }
    var isVerified: Bool { get }

    var isLoadingInitial: Bool { get }
    var isLoadingMoreActivity: Bool { get }
    var loadError: String? { get }
    /// Error scoped to the activity fetch; drives the activity tab's error card.
    var activityLoadError: String? { get }
    var hasMoreActivity: Bool { get }

    var activeTab: RewardsTab { get set }
    var howToEarnSheetVisible: Bool { get set }
    /// Drives the reward-detail bottom sheet. Set to non-nil to present, nil to dismiss.
    var selectedReward: RewardDetailViewItem? { get set }

    func loadInitial() async
    func loadNextActivityPage() async
    func refresh() async
    /// Invokes the navigation action injected at construction to send the user
    /// to the property list.
    func tappedApplyToInvestment()
    /// Dispatches the "Code copied" toast via `ToastPresenter` when a
    /// referral code exists.
    func handleCopiedReferralCode()
    func tappedGetVerified(via onboardingManager: OnboardingManager)
    /// Handles a tap on an activity row. Presents the detail sheet for
    /// `.earned`, `.refunded`, and `.spent` rows; pushes the investment detail
    /// screen for `.investmentApplied` rows via the injected navigation action.
    func tappedActivity(item: RewardActivityViewItem)
}
