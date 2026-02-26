//
//  PropertyDetailTopBar.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import SwiftUI

struct PropertyDetailTopBarView: View {
    let cartItemCount: Int
    let onBack: () -> Void
    let onShare: () -> Void
    let onFavorite: () -> Void
    let onCart: () -> Void

    var body: some View {
        HStack {
            CircledButton(type: .back) {
                onBack()
            }

            Spacer()

            HStack(spacing: 12) {
                CircledButton(type: .share) {
                    onShare()
                }

                CircledButton(type: .star) {
                    onFavorite()
                }

                CircledButton(type: .bell, badgeCount: 9) { }

                CircledButton(type: .cart, badgeCount: cartItemCount) {
                    onCart()
                }
            }
        }
    }
}
