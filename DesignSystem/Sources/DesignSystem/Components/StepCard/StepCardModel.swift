//
//  StepCardModel.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - StepCardModel

/// Data model for a single "How it Works" step displayed in `StepCard` and `StepCardCarousel`.
public struct StepCardModel {

    // MARK: - Properties

    public let stepNumber: Int
    public let totalSteps: Int
    public let title: String
    public let description: String
    public let illustration: Image

    // MARK: - Initialization

    public init(
        stepNumber: Int,
        totalSteps: Int,
        title: String,
        description: String,
        illustration: Image
    ) {
        self.stepNumber = stepNumber
        self.totalSteps = totalSteps
        self.title = title
        self.description = description
        self.illustration = illustration
    }
}
