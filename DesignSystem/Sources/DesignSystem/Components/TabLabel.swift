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
        Label(tab.rawValue, image: tab.iconName)
    }
}
