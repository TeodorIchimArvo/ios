//
//  StepCardModel.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Step Card Model
public struct StepCardModel {
    public let stepNumber: Int
    public let totalSteps: Int
    public let stepIndicatorText: String
    public let description: String
    public let actionButtonText: String
    public let isActionEnabled: Bool
    public let tipText: String?
    public let illustration: String
    
    public init(
        stepNumber: Int,
        totalSteps: Int,
        stepIndicatorText: String,
        description: String,
        actionButtonText: String,
        isActionEnabled: Bool = true,
        tipText: String? = nil,
        illustration: String
    ) {
        self.stepNumber = stepNumber
        self.totalSteps = totalSteps
        self.stepIndicatorText = stepIndicatorText
        self.description = description
        self.actionButtonText = actionButtonText
        self.isActionEnabled = isActionEnabled
        self.tipText = tipText
        self.illustration = illustration
    }
}

// MARK: - Step Card Action
public struct StepCardAction {
    public let onActionTapped: () -> Void
    
    public init(onActionTapped: @escaping () -> Void) {
        self.onActionTapped = onActionTapped
    }
}
