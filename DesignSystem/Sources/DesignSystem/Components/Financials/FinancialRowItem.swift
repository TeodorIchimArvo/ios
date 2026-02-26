//
//  FinancialRowItem.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

/// A single data row displayed inside `FinancialsCard`.
public struct FinancialRowItem: Identifiable {

    // MARK: - Properties

    public let id: UUID
    public let label: String
    public let value: String
    /// Overrides the default value text colour. Use `Color.statusSuccessGreenAlt` for totals.
    public let valueColor: Color
    /// Optional callback invoked when the info icon is tapped.
    public let onInfoTapped: (() -> Void)?

    // MARK: - Initialization

    public init(
        id: UUID = UUID(),
        label: String,
        value: String,
        valueColor: Color = Color.textVeryDarkGray,
        onInfoTapped: (() -> Void)? = nil
    ) {
        self.id = id
        self.label = label
        self.value = value
        self.valueColor = valueColor
        self.onInfoTapped = onInfoTapped
    }
}
