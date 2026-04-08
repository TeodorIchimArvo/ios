//
//  StepCardModel.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - StepCardStatusBadge

/// A status badge displayed between the title and description in a `StepCard`.
public struct StepCardStatusBadge {

    // MARK: - Properties

    public let text: String
    public let systemIconName: String
    public let textColor: Color
    public let backgroundColor: Color

    // MARK: - Initialization

    public init(
        text: String,
        systemIconName: String,
        textColor: Color,
        backgroundColor: Color
    ) {
        self.text = text
        self.systemIconName = systemIconName
        self.textColor = textColor
        self.backgroundColor = backgroundColor
    }
}

// MARK: - StepCardCurrencyDisplay

/// A currency amount with dirham icon displayed after the secondary title in a `StepCard`.
public struct StepCardCurrencyDisplay {

    // MARK: - Properties

    public let amount: Double
    public let color: Color

    // MARK: - Initialization

    public init(amount: Double, color: Color) {
        self.amount = amount
        self.color = color
    }
}

// MARK: - StepCardActionButton

/// An optional action button displayed below the description in a `StepCard`.
public struct StepCardActionButton {

    // MARK: - Properties

    public let title: String
    public let isEnabled: Bool
    public let action: (() -> Void)?

    // MARK: - Initialization

    public init(
        title: String,
        isEnabled: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.isEnabled = isEnabled
        self.action = action
    }
}

// MARK: - StepCardLayout

/// Controls illustration placement within a `StepCard`.
public enum StepCardLayout {
    /// Illustration beside the text at top-right (default).
    case inline
    /// Illustration below the text at bottom-right.
    case bottomTrailing
}

// MARK: - StepCardModel

/// Data model for a single step displayed in `StepCard` and `StepCardCarousel`.
public struct StepCardModel {

    // MARK: - Properties

    public let stepNumber: Int
    public let totalSteps: Int
    public let title: String
    public let description: String
    public let illustration: Image
    public let layout: StepCardLayout
    public let statusBadge: StepCardStatusBadge?
    public let secondaryTitle: String?
    public let currencyDisplay: StepCardCurrencyDisplay?
    public let actionButton: StepCardActionButton?

    // MARK: - Initialization

    public init(
        stepNumber: Int,
        totalSteps: Int,
        title: String,
        description: String,
        illustration: Image,
        layout: StepCardLayout = .inline,
        statusBadge: StepCardStatusBadge? = nil,
        secondaryTitle: String? = nil,
        currencyDisplay: StepCardCurrencyDisplay? = nil,
        actionButton: StepCardActionButton? = nil
    ) {
        self.stepNumber = stepNumber
        self.totalSteps = totalSteps
        self.title = title
        self.description = description
        self.illustration = illustration
        self.layout = layout
        self.statusBadge = statusBadge
        self.secondaryTitle = secondaryTitle
        self.currencyDisplay = currencyDisplay
        self.actionButton = actionButton
    }
}
