//
//  InvestmentStrategyDocumentItem.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import Foundation

// MARK: - InvestmentStrategyDocumentItem

/// A document item displayed inside the expandable Documents dropdown of `InvestmentStrategyCard`.
///
/// When `badge` is `nil` the item is rendered in "Investment Memo" style
/// (subtitle in outline1 colour, no badge). When `badge` is non-nil it is
/// rendered as a standard document row (title + badge, optional description).
public struct InvestmentStrategyDocumentItem: Identifiable {

    // MARK: - Properties

    public let id: UUID
    public let title: String

    /// Optional badge text shown inline after the title ("Sample", "Coming Soon", …).
    /// Pass `nil` to render this item in Investment Memo header style.
    public let badge: String?

    /// Short description shown below the title row.
    /// For Investment Memo items this is typically the property name.
    public let description: String?

    /// Action invoked when the user taps the English document link.
    public let onOpenEnglish: (() -> Void)?

    /// Action invoked when the user taps the Arabic document link.
    public let onOpenArabic: (() -> Void)?

    // MARK: - Initialization

    public init(
        title: String,
        badge: String? = nil,
        description: String? = nil,
        onOpenEnglish: (() -> Void)? = nil,
        onOpenArabic: (() -> Void)? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.badge = badge
        self.description = description
        self.onOpenEnglish = onOpenEnglish
        self.onOpenArabic = onOpenArabic
    }
}
