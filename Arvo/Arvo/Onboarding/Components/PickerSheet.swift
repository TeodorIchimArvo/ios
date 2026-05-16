//
//  PickerSheet.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import DesignSystem
import Networking

/// Generic picker sheet component for selecting options
public struct PickerSheet<Item: Identifiable>: View {
    let items: [Item]
    let title: String
    let isPresented: Binding<Bool>
    let onSelect: (Item) -> Void
    let itemContent: (Item) -> AnyView
    
    @State private var contentHeight: CGFloat = 300
    
    public init<Content: View>(
        items: [Item],
        title: String,
        isPresented: Binding<Bool>,
        onSelect: @escaping (Item) -> Void,
        @ViewBuilder itemContent: @escaping (Item) -> Content
    ) {
        self.items = items
        self.title = title
        self.isPresented = isPresented
        self.onSelect = onSelect
        self.itemContent = { item in
            AnyView(itemContent(item))
        }
    }
    
    @State private var scrollOffset: CGFloat = 0
    
    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        Button(action: {
                            onSelect(item)
                            isPresented.wrappedValue = false
                        }) {
                            HStack {
                                itemContent(item)
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 20)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())

                        if index < items.count - 1 {
                            Divider()
                                .padding(.horizontal, 20)
                        }
                    }
                }
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                let totalHeight = geometry.size.height
                                contentHeight = min(totalHeight + 44 + 50, UIScreen.main.bounds.height * 0.8)
                            }
                            .onChange(of: geometry.size.height) { _, newHeight in
                                let totalHeight = newHeight
                                contentHeight = min(totalHeight + 44 + 50, UIScreen.main.bounds.height * 0.8)
                            }
                            .preference(key: ContentHeightKey.self, value: geometry.size.height)
                    }
                )
                .background(
                    GeometryReader { geometry in
                        Color.clear.preference(
                            key: ScrollOffsetPreferenceKey.self,
                            value: geometry.frame(in: .named("scroll")).minY
                        )
                    }
                )
            }
            .coordinateSpace(name: "scroll")
            .scrollContentBackground(.hidden)
            .background(Color.white)
            .navigationTitle(scrollOffset < -10 ? "" : title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.white, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isPresented.wrappedValue = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.blinker(size: 24))
                            .foregroundColor(.gray)
                    }
                }
            }
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                scrollOffset = value
            }
            .onPreferenceChange(ContentHeightKey.self) { height in
                // Calculate total height: content + navigation bar (44) + safe area top (50)
                // Cap at 80% of screen height for scrolling
                contentHeight = min(height + 44 + 50, UIScreen.main.bounds.height * 0.8)
            }
        }
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Convenience initializers

public extension PickerSheet where Item == DropdownOption {
    /// Convenience initializer for DropdownOption items with default text display
    init(
        items: [DropdownOption],
        title: String,
        isPresented: Binding<Bool>,
        onSelect: @escaping (DropdownOption) -> Void
    ) {
        self.init(
            items: items,
            title: title,
            isPresented: isPresented,
            onSelect: onSelect,
            itemContent: { option in
                Text(option.title)
                    .font(.blinker(size: 16))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)
            }
        )
    }
}

public extension PickerSheet where Item == DesignSystem.Country {
    /// Convenience initializer for Country items with flag and phone code display
    init(
        items: [DesignSystem.Country],
        title: String,
        isPresented: Binding<Bool>,
        onSelect: @escaping (DesignSystem.Country) -> Void
    ) {
        self.init(
            items: items,
            title: title,
            isPresented: isPresented,
            onSelect: onSelect,
            itemContent: { country in
                HStack {
                    Text(country.flag)
                        .font(.blinker(size: 20))
                    
                    Text(country.name)
                        .font(.blinker(size: 16))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Text(country.phoneCode)
                        .font(.blinker(size: 16))
                        .foregroundColor(.gray)
                }
            }
        )
    }
}

public extension PickerSheet where Item == LocalizedCountry {
    /// Convenience initializer for LocalizedCountry items with flag and phone code display
    init(
        items: [LocalizedCountry],
        title: String,
        isPresented: Binding<Bool>,
        onSelect: @escaping (LocalizedCountry) -> Void
    ) {
        self.init(
            items: items,
            title: title,
            isPresented: isPresented,
            onSelect: onSelect,
            itemContent: { localizedCountry in
                HStack {
                    Text(Self.flagEmoji(for: localizedCountry.code))
                        .font(.blinker(size: 20))
                    
                    Text(localizedCountry.name)
                        .font(.blinker(size: 16))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Text(localizedCountry.country.phonePrefix)
                        .font(.blinker(size: 16))
                        .foregroundColor(.gray)
                }
            }
        )
    }
    
    /// Get flag emoji from country code
    private static func flagEmoji(for countryCode: String) -> String {
        let base: UInt32 = 127397
        var result = ""
        for scalar in countryCode.uppercased().unicodeScalars {
            if let emojiScalar = UnicodeScalar(base + scalar.value) {
                result += String(Character(emojiScalar))
            }
        }
        return result.isEmpty ? "🏳️" : result
    }
}

// MARK: - Preference Key

private struct ContentHeightKey: PreferenceKey {
    nonisolated(unsafe) static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct ScrollOffsetPreferenceKey: PreferenceKey {
    nonisolated(unsafe) static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

