//
//  ExitOptionModel.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 12.02.2026.
//

import SwiftUI

/// Data model representing a single exit option displayed in `ExitStrategyCard`.
public struct ExitOptionModel: Identifiable {

    // MARK: - Properties

    public let id: UUID
    public let icon: Image
    public let title: String
    public let description: String?
    public let readMoreLabel: String
    public let isInitiallyExpanded: Bool
    public let onReadMoreTapped: (() -> Void)?

    // MARK: - Initialization

    /// Creates an exit option model.
    /// - Parameters:
    ///   - id: Unique identifier. Defaults to a new UUID.
    ///   - icon: Icon image displayed on the leading edge of the row.
    ///   - title: Primary label for the exit option.
    ///   - description: Body text shown when the row is expanded.
    ///   - readMoreLabel: Label for the read-more link. Defaults to `"Read more"`.
    ///   - isInitiallyExpanded: Whether the row starts expanded. Defaults to `false`.
    ///   - onReadMoreTapped: Optional action invoked when the read-more link is tapped.
    ///     Pass `nil` to hide the link entirely.
    public init(
        id: UUID = UUID(),
        icon: Image,
        title: String,
        description: String? = nil,
        readMoreLabel: String = "Read more",
        isInitiallyExpanded: Bool = false,
        onReadMoreTapped: (() -> Void)? = nil
    ) {
        self.id = id
        self.icon = icon
        self.title = title
        self.description = description
        self.readMoreLabel = readMoreLabel
        self.isInitiallyExpanded = isInitiallyExpanded
        self.onReadMoreTapped = onReadMoreTapped
    }
}
