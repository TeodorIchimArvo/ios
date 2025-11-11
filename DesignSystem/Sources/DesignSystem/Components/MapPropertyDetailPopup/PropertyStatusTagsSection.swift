//
//  PropertyStatusTagsSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays property status tags as pills with icons
struct PropertyStatusTagsSection: View {
    // MARK: - Properties

    private let status: [PropertyStatus]

    // MARK: - Design Constants

    private let tagSpacing: CGFloat = 8
    private let tagPadding: CGFloat = 6
    private let tagCornerRadius: CGFloat = 12
    private let iconSize: CGFloat = 12

    // MARK: - Initialization

    init(status: [PropertyStatus]) {
        self.status = status
    }

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(status, id: \.self) { currentStatus in
                statusTag(currentStatus)
            }
        }
    }

    // MARK: - Subviews

    private func statusTag(_ propertyStatus: PropertyStatus) -> some View {
        HStack(spacing: 4) {
            Image(systemName: statusIcon(for: propertyStatus))
                .font(.system(size: iconSize))
                .foregroundColor(statusTextColor(for: propertyStatus))

            Text(propertyStatus.rawValue)
                .font(.blinker(size: 12))
                .foregroundColor(statusTextColor(for: propertyStatus))
        }
        .padding(.horizontal, tagPadding)
        .padding(.vertical, 4)
        .background(statusBackgroundColor(for: propertyStatus))
        .cornerRadius(tagCornerRadius)
    }

    // MARK: - Helpers

    private func statusIcon(for status: PropertyStatus) -> String {
        switch status {
        case .available:
            return "briefcase.fill"
        case .vacant:
            return "key.fill"
        case .occupied:
            return "person.fill"
        case .reserved:
            return "clock.fill"
        }
    }

    private func statusTextColor(for status: PropertyStatus) -> Color {
        switch status {
        case .available:
            return .white
        case .vacant:
            return .textDarkGray
        case .occupied:
            return .textDarkGray
        case .reserved:
            return .textDarkGray
        }
    }

    private func statusBackgroundColor(for status: PropertyStatus) -> Color {
        switch status {
        case .available:
            return .statusAvailableBlue
        case .vacant:
            return .tagBackgroundGray
        case .occupied:
            return .tagBackgroundGray
        case .reserved:
            return .tagBackgroundGray
        }
    }
}
