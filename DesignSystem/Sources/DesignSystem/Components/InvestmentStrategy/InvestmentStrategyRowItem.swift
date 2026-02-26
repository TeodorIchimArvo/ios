//
//  InvestmentStrategyRowItem.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

/// A single info row displayed inside an `InvestmentStrategyCard` tab.
public struct InvestmentStrategyRowItem: Identifiable {

    // MARK: - Properties

    public let id: UUID
    public let title: String
    public let description: String
    /// Optional trailing illustration rendered at ~80×72 pt.
    public let illustration: Image?

    // MARK: - Initialization

    public init(
        id: UUID = UUID(),
        title: String,
        description: String,
        illustration: Image? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.illustration = illustration
    }
}
