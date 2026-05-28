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

    func loadInitial() async
    func loadNextActivityPage() async
    func refresh() async
    /// "Coming soon" toast is dispatched via `ToastPresenter` — no view-level
    /// state to bind against.
    func tappedApplyToInvestment()
    /// Dispatches the "Code copied" toast via `ToastPresenter` when a
    /// referral code exists.
    func handleCopiedReferralCode()
    func tappedGetVerified(via onboardingManager: OnboardingManager)
}
