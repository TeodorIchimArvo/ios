//
//  WealthSourceStepView.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct WealthSourceStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showPicker: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            wealthSourceField
            detailsField

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showPicker) {
            MultiSelectPickerSheet(
                items: DropdownOption.wealthSourceOptions,
                title: "Source of Funds",
                selection: pickerSelectionBinding,
                isPresented: $showPicker,
                itemTitle: { $0.title }
            )
        }
    }

    private var wealthSourceField: some View {
        VStack(alignment: .leading, spacing: 6) {
            KYCFieldLabel(text: "Wealth Source")
            Button(action: { showPicker = true }) {
                HStack(alignment: .top, spacing: 8) {
                    chipsOrPlaceholder
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(KYCColors.sand5)
                        .frame(width: 20, height: 20)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(minHeight: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(KYCColors.cardFillMedium)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(KYCColors.cardOutline1, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var chipsOrPlaceholder: some View {
        if viewModel.userData.wealthSources.isEmpty {
            Text("Select all that apply")
                .font(.blinker(size: 16))
                .foregroundColor(KYCColors.sand5)
                .padding(.vertical, 2)
        } else {
            chipsRow
        }
    }

    private var chipsRow: some View {
        WrapHStack(spacing: 8, runSpacing: 8) {
            ForEach(viewModel.userData.wealthSources, id: \.self) { title in
                RemovableTagChip(title: title) {
                    viewModel.removeWealthSource(title)
                }
            }
        }
    }

    private var detailsField: some View {
        VStack(alignment: .leading, spacing: 6) {
            KYCFieldLabel(text: "Tell us a bit more")
            KYCTextInput(
                text: Binding(
                    get: { viewModel.userData.wealthSourceDetails },
                    set: { viewModel.updateUserData(\.wealthSourceDetails, value: $0) }
                ),
                placeholder: "Type your source of funds"
            )
        }
    }

    private var pickerSelectionBinding: Binding<Set<DropdownOption>> {
        Binding(
            get: {
                let selectedTitles = Set(viewModel.userData.wealthSources)
                return Set(DropdownOption.wealthSourceOptions.filter { selectedTitles.contains($0.title) })
            },
            set: { newSelection in
                let orderedTitles = DropdownOption.wealthSourceOptions
                    .filter { newSelection.contains($0) }
                    .map(\.title)
                viewModel.updateUserData(\.wealthSources, value: orderedTitles)
            }
        )
    }
}

private struct RemovableTagChip: View {
    let title: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundColor(KYCColors.sand2)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(KYCColors.sand5)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(KYCColors.cardOutline1, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct WrapHStack: Layout {
    var spacing: CGFloat = 8
    var runSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let rows = arrange(subviews: subviews, maxWidth: maxWidth)
        let height = rows.reduce(CGFloat(0)) { partial, row in
            partial + row.height + (partial == 0 ? 0 : runSpacing)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : rows.map(\.width).max() ?? 0,
                      height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrange(subviews: subviews, maxWidth: bounds.width)
        var yCursor = bounds.minY
        for row in rows {
            var xCursor = bounds.minX
            for entry in row.entries {
                let size = subviews[entry.index].sizeThatFits(.unspecified)
                subviews[entry.index].place(at: CGPoint(x: xCursor, y: yCursor),
                                            anchor: .topLeading,
                                            proposal: ProposedViewSize(size))
                xCursor += size.width + spacing
            }
            yCursor += row.height + runSpacing
        }
    }

    private func arrange(subviews: Subviews, maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = [Row()]
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            let currentRowWidth = rows[rows.count - 1].width
            let projected = currentRowWidth == 0 ? size.width : currentRowWidth + spacing + size.width
            if projected > maxWidth && !rows[rows.count - 1].entries.isEmpty {
                rows.append(Row())
            }
            rows[rows.count - 1].add(index: index, size: size, spacing: spacing)
        }
        return rows
    }

    private struct Row {
        private(set) var entries: [Entry] = []
        private(set) var width: CGFloat = 0
        private(set) var height: CGFloat = 0
        mutating func add(index: Int, size: CGSize, spacing: CGFloat) {
            let leading = entries.isEmpty ? 0 : spacing
            entries.append(Entry(index: index, size: size))
            width += leading + size.width
            height = max(height, size.height)
        }
        struct Entry { let index: Int; let size: CGSize }
    }
}
