//
//  MultiSelectPickerSheet.swift
//  Arvo
//

import SwiftUI
import DesignSystem

public struct MultiSelectPickerSheet<Item: Identifiable & Hashable>: View {
    let items: [Item]
    let title: String
    @Binding var selection: Set<Item>
    let isPresented: Binding<Bool>
    let itemTitle: (Item) -> String

    @State private var contentHeight: CGFloat = 320

    public init(
        items: [Item],
        title: String,
        selection: Binding<Set<Item>>,
        isPresented: Binding<Bool>,
        itemTitle: @escaping (Item) -> String
    ) {
        self.items = items
        self.title = title
        self._selection = selection
        self.isPresented = isPresented
        self.itemTitle = itemTitle
    }

    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        row(for: item)
                        if index < items.count - 1 {
                            Divider().padding(.horizontal, 20)
                        }
                    }
                }
                .background(heightProbe)
            }
            .scrollContentBackground(.hidden)
            .background(Color.white)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.white, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { isPresented.wrappedValue = false }
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.primaryOrange)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isPresented.wrappedValue = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
    }

    private func row(for item: Item) -> some View {
        let isSelected = selection.contains(item)
        return Button { toggle(item) } label: {
            HStack(spacing: 12) {
                checkbox(isOn: isSelected)
                Text(itemTitle(item))
                    .font(.blinker(size: 16))
                    .foregroundColor(.black)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func checkbox(isOn: Bool) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .stroke(isOn ? Color.primaryOrange : KYCColors.cardOutline1, lineWidth: 1.5)
            .background(RoundedRectangle(cornerRadius: 4).fill(isOn ? Color.primaryOrange : Color.clear))
            .frame(width: 20, height: 20)
            .overlay {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
    }

    private func toggle(_ item: Item) {
        if selection.contains(item) {
            selection.remove(item)
            return
        }
        selection.insert(item)
    }

    private var heightProbe: some View {
        GeometryReader { geo in
            Color.clear.onAppear { update(geo.size.height) }
                .onChange(of: geo.size.height) { _, new in update(new) }
        }
    }

    private func update(_ contentSize: CGFloat) {
        contentHeight = min(contentSize + 100, UIScreen.main.bounds.height * 0.85)
    }
}
