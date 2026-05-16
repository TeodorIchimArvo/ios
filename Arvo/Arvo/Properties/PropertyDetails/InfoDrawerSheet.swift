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
}

struct InfoDrawerSheet: View {
    let content: InfoDrawerContent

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
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 16)
    }
}

extension View {
    /// Presents the shared `InfoDrawerSheet` driven by an optional
    /// `InfoDrawerContent` state. Detents and chrome are uniform across
    /// every info-icon drawer on the property-detail screen.
    func infoDrawer(_ content: Binding<InfoDrawerContent?>) -> some View {
        sheet(item: content) { drawer in
            InfoDrawerSheet(content: drawer)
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
