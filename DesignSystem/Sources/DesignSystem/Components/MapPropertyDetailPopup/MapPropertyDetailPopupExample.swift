//
//  MapPropertyDetailPopupExample.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Example view demonstrating MapPropertyDetailPopup usage
struct MapPropertyDetailPopupExample: View {
    @State private var showPopup = false

    var body: some View {
        ZStack {
            // Simulated map background
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.2),
                    Color.green.opacity(0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack {
                Button("Show Property Details") {
                    showPopup.toggle()
                }
                .buttonStyle(.borderedProminent)

                Spacer()
            }
            .padding(.top, 50)

            if showPopup {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showPopup = false
                    }

                VStack {
                    Spacer()

                    MapPropertyDetailPopup(
                        model: .mock(),
                        onViewDetails: {
                            print("View property tapped")
                            showPopup = false
                        }
                    )
                    .padding(20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(response: 0.3), value: showPopup)
    }
}

// MARK: - Preview

#Preview("Interactive Example") {
    MapPropertyDetailPopupExample()
}

#Preview("With Popup Visible") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        VStack {
            Spacer()

            MapPropertyDetailPopup(
                model: .mock(),
                onViewDetails: { print("View property") }
            )
            .padding(20)
        }
    }
}
