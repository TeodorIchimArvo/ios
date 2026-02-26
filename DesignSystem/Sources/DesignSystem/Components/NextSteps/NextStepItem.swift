//
//  NextStepItem.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

/// A single step row displayed inside `NextStepsCard`.
public struct NextStepItem: Identifiable {

    // MARK: - Properties

    public let id: UUID
    public let title: String
    public let description: String
    /// Illustration rendered at the trailing edge of the row (~64×64 pt).
    public let illustration: Image

    // MARK: - Initialization

    public init(
        id: UUID = UUID(),
        title: String,
        description: String,
        illustration: Image
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.illustration = illustration
    }
}
