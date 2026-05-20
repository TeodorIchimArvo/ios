//
//  ConvenienceFeeInfo.swift
//  Arvo
//

import DesignSystem
import SwiftUI

/// Single source of truth for the Convenience Fee explanatory drawer.
///
/// Every flow that surfaces a "Convenience Fee" label reuses this content and
/// the `ConvenienceFeeInfoButton` so the copy and behaviour stay identical.
/// Copy is verbatim from the Figma handoff (node 1075:188470).
enum ConvenienceFeeInfo {
    static let drawerContent = InfoDrawerContent(
        title: "Convenience Fee",
        body: "Bank transfer is our standard funding method and carries no fee. Debit card payments are offered as a faster alternative; the convenience fee covers the processing cost charged by the card networks.",
        confirmTitle: "Got It"
    )
}

/// Tappable info (ⓘ) icon that opens the shared Convenience Fee drawer.
///
/// Enforces a 44×44pt hit area so it satisfies the accessibility acceptance
/// criterion regardless of the surrounding layout.
struct ConvenienceFeeInfoButton: View {
    @Binding private var activeInfoDrawer: InfoDrawerContent?

    init(activeInfoDrawer: Binding<InfoDrawerContent?>) {
        self._activeInfoDrawer = activeInfoDrawer
    }

    var body: some View {
        Button {
            activeInfoDrawer = ConvenienceFeeInfo.drawerContent
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 14))
                .foregroundStyle(Color.sand5)
                // Small layout footprint so it doesn't inflate compact fee
                // rows, but a 44×44pt hit area via an inset content shape
                // (contentShape does not affect surrounding layout).
                .frame(width: 20, height: 20)
                .contentShape(Rectangle().inset(by: -12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("About the Convenience Fee")
    }
}

#if DEBUG
#Preview("Convenience Fee Drawer") {
    Color.uiBackground
        .ignoresSafeArea()
        .infoDrawer(.constant(ConvenienceFeeInfo.drawerContent))
}
#endif
