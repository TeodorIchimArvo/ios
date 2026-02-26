//
//  ExitStrategyCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 12.02.2026.
//

import SwiftUI

// MARK: - Exit Strategy Card

/// A card that presents an exit strategy with a title, a description, and a
/// list of expandable exit options. Each option can be individually expanded
/// to reveal its description and an optional "Read more" link.
///
/// Usage:
/// ```swift
/// ExitStrategyCard(
///     title: "Exit Strategy",
///     description: "We encourage a holding period of 5 years…",
///     options: [
///         ExitOptionModel(
///             icon: Image("exit-sale"),
///             title: "Early Property Sale",
///             description: "Investors can initiate a governance proposal…",
///             isInitiallyExpanded: true,
///             onReadMoreTapped: { /* navigate */ }
///         ),
///         ExitOptionModel(
///             icon: Image("exit-windows"),
///             title: "Bi-Annual Exit Windows",
///             description: "Exit windows are available every six months…"
///         )
///     ]
/// )
/// ```
public struct ExitStrategyCard: View {

    // MARK: - Properties

    let title: String
    let description: String
    let options: [ExitOptionModel]

    // MARK: - Initialization

    /// Creates an exit strategy card.
    /// - Parameters:
    ///   - title: Card heading displayed at the top.
    ///   - description: Introductory body text shown below the heading.
    ///   - options: Ordered list of exit options to render as expandable rows.
    public init(
        title: String,
        description: String,
        options: [ExitOptionModel]
    ) {
        self.title = title
        self.description = description
        self.options = options
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection
            optionsSection
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Private Views

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDarkGray)

            Text(description)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.coolGray90)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var optionsSection: some View {
        ForEach(options) { option in
            ExitOptionRow(model: option)
        }
    }
}

// MARK: - Preview

#Preview("Exit Strategy Card") {
    ScrollView {
        ExitStrategyCard(
            title: "Exit Strategy",
            description: "We encourage a holding period of 5 years to avoid short term price volatility, but if you want to exit early there are two options for exits:",
            options: [
                ExitOptionModel(
                    icon: Image("exit-sale", bundle: .module),
                    title: "Early Property Sale",
                    description: "Investors can initiate a governance proposal to sell the property at any time.",
                    isInitiallyExpanded: true,
                    onReadMoreTapped: { print("Read more tapped") }
                ),
                ExitOptionModel(
                    icon: Image("exit-windows", bundle: .module),
                    title: "Bi-Annual Exit Windows",
                    description: "Exit windows are available every six months, allowing investors to sell their shares at market value.",
                    isInitiallyExpanded: false,
                    onReadMoreTapped: { print("Read more tapped") }
                )
            ]
        )
        .padding(16)
    }
    .background(Color.uiBackground)
}

#Preview("All Collapsed") {
    ExitStrategyCard(
        title: "Exit Strategy",
        description: "We encourage a holding period of 5 years to avoid short term price volatility, but if you want to exit early there are two options for exits:",
        options: [
            ExitOptionModel(
                icon: Image("exit-sale", bundle: .module),
                title: "Early Property Sale",
                description: "Investors can initiate a governance proposal to sell the property at any time.",
                isInitiallyExpanded: false
            ),
            ExitOptionModel(
                icon: Image("exit-windows", bundle: .module),
                title: "Bi-Annual Exit Windows",
                description: "Exit windows are available every six months.",
                isInitiallyExpanded: false
            )
        ]
    )
    .padding(16)
    .background(Color.uiBackground)
}
