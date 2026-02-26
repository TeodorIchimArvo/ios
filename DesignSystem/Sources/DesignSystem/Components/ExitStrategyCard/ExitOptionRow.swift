//
//  ExitOptionRow.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 12.02.2026.
//

import SwiftUI

// MARK: - Exit Option Row

/// A single expandable row within `ExitStrategyCard`.
/// Internal — not intended for standalone use outside the module.
struct ExitOptionRow: View {

    // MARK: - Properties

    let model: ExitOptionModel
    @State private var isExpanded: Bool

    // MARK: - Initialization

    init(model: ExitOptionModel) {
        self.model = model
        self._isExpanded = State(initialValue: model.isInitiallyExpanded)
    }

    // MARK: - Body

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            iconView
            contentStack
        }
    }

    // MARK: - Private Views

    private var iconView: some View {
        model.icon
            .resizable()
            .scaledToFit()
            .frame(width: 24, height: 24)
    }

    private var contentStack: some View {
        VStack(alignment: .leading, spacing: 5) {
            titleRow
            if isExpanded {
                expandedContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.easeInOut(duration: 0.3), value: isExpanded)
    }

    private var titleRow: some View {
        HStack(alignment: .center, spacing: 0) {
            Text(model.title)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textDarkBrownGray)
            Spacer()
            chevronButton
        }
    }

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 5) {
            descriptionTextIfNeeded
            readMoreButtonIfNeeded
        }
    }

    @ViewBuilder
    private var descriptionTextIfNeeded: some View {
        if let description = model.description {
            Text(description)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textDarkBrownGray)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var readMoreButtonIfNeeded: some View {
        if model.onReadMoreTapped != nil {
            Button(action: { model.onReadMoreTapped?() }) {
                Text(model.readMoreLabel)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textDarkBrownGray)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    private var chevronButton: some View {
        Button(action: toggleExpanded) {
            Circle()
                .fill(Color.white)
                .frame(width: 30, height: 30)
                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 2)
                .overlay {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Color.textDarkBrownGray)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .animation(.easeInOut(duration: 0.3), value: isExpanded)
                }
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Private Methods

    private func toggleExpanded() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isExpanded.toggle()
        }
    }
}
