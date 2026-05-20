//
//  InfoDrawerSheet.swift
//  Arvo
//
//  Created by Farid Shabonov on 16.05.2026.
//

import DesignSystem
import SwiftUI

struct InfoDrawerContent: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let body: String
    /// When set, a primary dismiss button with this title is shown pinned to
    /// the bottom of the drawer. `nil` keeps the drag/backdrop-only behaviour
    /// used by the existing Property Details info drawers.
    var confirmTitle: String? = nil
}

struct InfoDrawerSheet: View {
    let content: InfoDrawerContent
    /// Invoked when the confirm button is tapped. The `infoDrawer` modifier
    /// wires this to clear the presenting binding so the sheet dismisses
    /// reliably (more robust than `@Environment(\.dismiss)` inside sheets).
    var onConfirm: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(content.title)
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDark)

            Text(content.body)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.sand6)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            confirmButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 16)
    }

    @ViewBuilder
    private var confirmButton: some View {
        if let confirmTitle = content.confirmTitle {
            // Plain Button + DesignSystem `SecondaryOutlineButtonStyle`:
            // `PrimaryButton`'s internal long-press gesture swallows taps
            // inside a sheet, so its action never fires.
            Button(action: onConfirm) {
                Text(confirmTitle)
            }
            .buttonStyle(.secondaryOutline)
        }
    }
}

extension View {
    /// Presents the shared `InfoDrawerSheet` driven by an optional
    /// `InfoDrawerContent` state. Detents and chrome are uniform across
    /// every info-icon drawer on the property-detail screen.
    func infoDrawer(_ content: Binding<InfoDrawerContent?>) -> some View {
        sheet(item: content) { drawer in
            InfoDrawerSheet(content: drawer) { content.wrappedValue = nil }
                .presentationDetents([.fraction(0.30), .medium])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.uiBackground)
        }
    }
}

#if DEBUG
#Preview("Available Amount") {
    Color.uiBackground
        .ignoresSafeArea()
        .sheet(
            isPresented: .constant(true)
        ) {
            InfoDrawerSheet(
                content: InfoDrawerContent(
                    title: "Available Amount",
                    body: "The remaining amount needed to fully fund this property. This includes the property price as well as transaction costs and fees such as the title deed transfer fee, trustee costs, and Arvo fees. The full breakdown can be seen in the Financials or in the Projections document."
                )
            )
            .presentationDetents([.fraction(0.30), .medium])
            .presentationDragIndicator(.visible)
            .presentationBackground(Color.uiBackground)
        }
}
#endif
