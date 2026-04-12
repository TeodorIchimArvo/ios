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
    let notificationCount: Int
    let onBack: () -> Void
    let onShare: () -> Void
    let onFavorite: () -> Void
    let onNotification: () -> Void
    let onCart: () -> Void

    var body: some View {
        HStack {
            CircledButton(type: .back) {
                onBack()
            }

            Spacer()

            HStack(spacing: 16) {
                CircledButton(type: .share) {
                    onShare()
                }

                CircledButton(type: .star) {
                    onFavorite()
                }

                CircledButton(type: .bell, badgeCount: notificationCount) {
                    onNotification()
                }

                CircledButton(type: .cart, badgeCount: cartItemCount) {
                    onCart()
                }
            }
        }
    }
}
