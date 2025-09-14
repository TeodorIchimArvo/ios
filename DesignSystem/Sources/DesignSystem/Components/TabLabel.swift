//
//  TabLabel.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI

public struct TabLabel: View {
    private let tab: AppTab

    public init(tab: AppTab) {
        self.tab = tab
    }

    public var body: some View {
        VStack(spacing: 4) {
            Image(tab.iconName, bundle: Bundle.module)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)

            Text(tab.rawValue)
                .font(.system(size: 10, weight: .medium))
        }
    }
}
