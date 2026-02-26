//
//  DocumentsDropdown.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

// MARK: - ContentHeightKey

private struct ContentHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - DocumentsDropdown

/// A self-contained expandable "Documents" button with a floating dropdown panel.
///
/// When tapped the button expands a panel that floats over content below it
/// without pushing siblings down (overlay pattern). The component manages its
/// own expanded/collapsed state internally.
///
/// The first item in `documents` is rendered in Investment Memo style
/// (title SemiBold 16, subtitle SemiBold 12 in outline colour, no badge).
/// All subsequent items are rendered as standard document rows
/// (title + badge, optional description, language links).
///
/// Usage:
/// ```swift
/// VStack {
///     DocumentsDropdown(documents: documents)
///     bodyText   // stays in its original position; panel floats over it
/// }
/// ```
public struct DocumentsDropdown: View {

    // MARK: - Properties

    private let documents: [InvestmentStrategyDocumentItem]
    private let maxHeight: CGFloat

    @State private var isExpanded: Bool = false
    @State private var contentHeight: CGFloat = 0

    // MARK: - Initialization

    public init(documents: [InvestmentStrategyDocumentItem], maxHeight: CGFloat = 250) {
        self.documents = documents
        self.maxHeight = maxHeight
    }

    // MARK: - Body

    public var body: some View {
        accordionButton
            .overlay(alignment: .topLeading) {
                if isExpanded && !documents.isEmpty {
                    dropdownPanel
                        .offset(y: 50)
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
    }

    // MARK: - Accordion Button

    private var accordionButton: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.3)) {
                isExpanded.toggle()
            }
        }) {
            HStack(spacing: 8) {
                Text("Documents")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDark)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.down")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .foregroundStyle(Color.textVeryDark)
                    .opacity(0.8)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .animation(.easeInOut(duration: 0.3), value: isExpanded)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(height: 44)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Dropdown Panel

    private var dropdownPanel: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 8) {
                if let first = documents.first {
                    investmentMemoRow(document: first)
                }

                if documents.count > 1 {
                    Divider()

                    ForEach(documents.dropFirst()) { document in
                        documentRow(document: document)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                GeometryReader { geo in
                    Color.clear
                        .preference(key: ContentHeightKey.self, value: geo.size.height)
                }
            )
        }
        .frame(height: contentHeight > 0 ? min(contentHeight, maxHeight) : maxHeight)
        .onPreferenceChange(ContentHeightKey.self) { contentHeight = $0 }
        .background(Color.cardBackgroundLight)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.mortar3, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
    }

    // MARK: - Row Views

    private func investmentMemoRow(document: InvestmentStrategyDocumentItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(document.title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)

            if let description = document.description {
                Text(description)
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundStyle(Color.outline1)
            }

            languageLinks(
                onOpenEnglish: document.onOpenEnglish,
                onOpenArabic: document.onOpenArabic
            )
        }
    }

    private func documentRow(document: InvestmentStrategyDocumentItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Text(document.title)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)

                    if let badge = document.badge {
                        Text(badge)
                            .font(.blinker(size: 16))
                            .foregroundStyle(Color.outline1)
                    }
                }

                if let description = document.description {
                    Text(description)
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.coolGray70)
                }
            }

            languageLinks(
                onOpenEnglish: document.onOpenEnglish,
                onOpenArabic: document.onOpenArabic
            )
        }
    }

    // MARK: - Language Links

    private func languageLinks(
        onOpenEnglish: (() -> Void)?,
        onOpenArabic: (() -> Void)?
    ) -> some View {
        HStack(spacing: 8) {
            externalLinkView(label: "English", action: onOpenEnglish)
            externalLinkView(label: "عربي", action: onOpenArabic)
        }
    }

    private func externalLinkView(label: String, action: (() -> Void)?) -> some View {
        Button(action: { action?() }) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundStyle(Color.textDarkBrownGray)
                Image(systemName: "arrow.up.right")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.textDarkBrownGray)
            }
            .padding(2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Documents Dropdown") {
    ScrollView {
        VStack(alignment: .leading, spacing: 8) {
            DocumentsDropdown(documents: [
                InvestmentStrategyDocumentItem(
                    title: "Investment Memo",
                    description: "Hartland Greens 6112",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
                InvestmentStrategyDocumentItem(
                    title: "Title Deed",
                    badge: "Sample",
                    description: "Lorem ipsum dolor sit amet consectetur.",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
                InvestmentStrategyDocumentItem(
                    title: "Share Certificate",
                    badge: "Sample",
                    description: "Lorem ipsum dolor sit amet consectetur.",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
                InvestmentStrategyDocumentItem(
                    title: "Rental Contract",
                    badge: "Sample",
                    description: "Lorem ipsum dolor sit amet consectetur.",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
                InvestmentStrategyDocumentItem(
                    title: "Document D",
                    badge: "Coming Soon",
                    description: "Lorem ipsum dolor sit amet consectetur.",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
            ])

            Text("Sobha Hartland Greens is a residential complex made up of 6 residential mid-rise buildings and located along the Sobha Hartland Boulevard.")
                .font(.blinker(size: 14))
                .foregroundStyle(Color.coolGray70)
        }
        .padding(16)
    }
    .background(Color.uiBackground)
}
