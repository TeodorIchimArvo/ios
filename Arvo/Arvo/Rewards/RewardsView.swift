//
//  RewardsView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct RewardsView: View {
    @Binding var path: [RewardsNavigation]
    
    var body: some View {
        NavigationStack(path: $path) {
           ButtonComponent()
            .navigationTitle(•"rewards_tab")
        }
    }
}
