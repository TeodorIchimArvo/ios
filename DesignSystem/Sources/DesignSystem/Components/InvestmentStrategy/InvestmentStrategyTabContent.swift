//
//  InvestmentStrategyTabContent.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import Foundation

/// A named tab containing a list of info rows for `InvestmentStrategyCard`.
public struct InvestmentStrategyTabContent: Identifiable {

    // MARK: - Properties

    public let id: UUID
    public let title: String
    public let rows: [InvestmentStrategyRowItem]

    // MARK: - Initialization

    public init(
        id: UUID = UUID(),
        title: String,
        rows: [InvestmentStrategyRowItem]
    ) {
        self.id = id
        self.title = title
        self.rows = rows
    }
}
