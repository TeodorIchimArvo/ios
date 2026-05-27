//
//  FAQAccordion.swift
//  DesignSystem
//

import SwiftUI

/// Vertically-stacked list of expand/collapse FAQ rows. Each row toggles
/// independently. Differs from `ExpandableCard` (a single bordered card)
/// in that this renders a flat list with separator hairlines.
public struct FAQAccordion: View {

    // MARK: - Item

    /// A single FAQ entry: a question and its expandable answer.
    ///
    /// `id` is required at every call site. Earlier versions defaulted `id`
    /// to `UUID()`, which broke pinned-row state at any natural call site —
    /// constructing the array inline in a view body regenerated new ids on
    /// every parent re-render (any `@Published` flip on the screen, e.g. a
    /// balance update or toast appearance), so `expandedId` pointed at a
    /// stale value and the open row collapsed unexpectedly.
    ///
    /// Forcing the caller to provide `id` makes identity a visible
    /// decision, not an invisible default. Callers should pin literal
    /// UUIDs (or any stable value the call site owns); the typical pattern
    /// is to declare them as `static let` next to the `Item` array so they
    /// survive any number of re-renders.
    public struct Item: Hashable, Sendable, Identifiable {
        public let id: UUID
        public let question: String
        public let answer: String

        /// Creates an FAQ item.
        /// - Parameters:
        ///   - id: Stable identity. Must outlive the parent view's re-renders
        ///     — pin a literal UUID via `UUID(uuidString:)` or hold one in
        ///     `static let`. Do **not** default to `UUID()` at the call site;
        ///     that's the exact footgun this signature is designed to prevent.
        ///   - question: The question shown in the collapsed header.
        ///   - answer: The answer revealed when the row is expanded.
        public init(id: UUID, question: String, answer: String) {
            self.id = id
            self.question = question
            self.answer = answer
        }
    }

    // MARK: - Properties

    private let items: [Item]
    @State private var expandedId: UUID?

    // MARK: - Initialization

    /// Creates an FAQ accordion.
    /// - Parameters:
    ///   - items: The FAQ entries rendered as rows.
    ///   - initiallyExpandedId: The id of the row expanded on first render,
    ///     or `nil` to start fully collapsed.
    public init(items: [Item], initiallyExpandedId: UUID? = nil) {
        #if DEBUG
        let ids = items.map(\.id)
        assert(
            ids.count == Set(ids).count,
            "FAQAccordion.Item ids must be unique within a single accordion — duplicate ids detected: \(ids)"
        )
        #endif
        self.items = items
        self._expandedId = State(initialValue: initiallyExpandedId)
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { pair in
                row(for: pair.element)
                if pair.offset < items.count - 1 {
                    // `Divider().background(_:)` paints the bounding box
                    // *behind* the divider line, not the line itself — the
                    // hairline kept rendering in the system grey. Use an
                    // explicit 1pt `Rectangle` so the stroke colour is
                    // actually visible.
                    Rectangle()
                        .fill(Color.strokeSoft100)
                        .frame(height: 1)
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.strokeSoft100, lineWidth: 1)
        )
    }

    // MARK: - Private

    @ViewBuilder
    private func row(for item: Item) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            headerButton(for: item)
            if expandedId == item.id {
                answerBody(for: item)
            }
        }
        .clipped()
    }

    private func headerButton(for item: Item) -> some View {
        Button {
            toggle(item)
        } label: {
            HStack(spacing: 12) {
                Text(item.question)
                    .font(.blinkerSemiBold(size: 15))
                    .foregroundStyle(Color.textDarkGray)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.textMediumGray)
                    .rotationEffect(.degrees(expandedId == item.id ? 180 : 0))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func answerBody(for item: Item) -> some View {
        Text(item.answer)
            .font(.blinker(size: 14))
            .foregroundStyle(Color.textMediumGray)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
            .transition(.opacity)
    }

    private func toggle(_ item: Item) {
        withAnimation(.easeInOut(duration: 0.25)) {
            expandedId = expandedId == item.id ? nil : item.id
        }
    }
}

// MARK: - Preview

#Preview("FAQAccordion") {
    let items: [FAQAccordion.Item] = [
        .init(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            question: "How are rewards earned?",
            answer: "You earn rewards by reaching investment milestones such as investing in your first property, hitting cumulative deposit thresholds, or referring a friend."
        ),
        .init(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            question: "When are rewards credited?",
            answer: "Rewards are credited automatically to your wallet within 24 hours of the milestone being achieved."
        ),
        .init(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            question: "Can I withdraw rewards?",
            answer: "Yes — reward AED behaves identically to any other wallet balance. You can withdraw it or use it to invest in another property."
        )
    ]

    return VStack(spacing: 20) {
        ZStack {
            Color.uiBackground
            FAQAccordion(items: items, initiallyExpandedId: items.first?.id)
                .padding()
        }
        ZStack {
            Color.black
            FAQAccordion(items: items)
                .padding()
        }
    }
    .padding()
}
