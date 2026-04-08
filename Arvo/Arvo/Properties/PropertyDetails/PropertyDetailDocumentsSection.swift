//
//  PropertyDetailDocumentsSection.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import MapTilerSDK
import Networking
import SwiftUI

// MARK: - Documents Section

struct PropertyDetailDocumentsSection: View {
    let documents: [PropertyDocument]

    @State private var selectedLanguage: DocumentLanguage = .english

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection

            if !documents.isEmpty {
                documentButtonsGrid
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Documents")
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 8) {
                Text("Download documents in:")
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)

                languageRadio(label: "English", language: .english)
                languageRadio(label: "عربي", language: .arabic)
            }
        }
    }

    // MARK: - Document Buttons

    private var documentButtonsGrid: some View {
        DocumentFlowLayout(spacing: 12) {
            ForEach(Array(documents.enumerated()), id: \.1.id) { index, document in
                documentButton(
                    title: index == 0 ? "Investment Memo" : document.title
                )
            }
        }
    }

    private func documentButton(title: String) -> some View {
        Button {
            // TODO: Open document
        } label: {
            HStack(spacing: 4) {
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                Image(systemName: "doc.text")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)
            }
            .padding(.horizontal, 16)
            .frame(height: 36)
            .background(Color.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Language Radio

    private func languageRadio(label: String, language: DocumentLanguage) -> some View {
        let isSelected = selectedLanguage == language
        return Button {
            selectedLanguage = language
        } label: {
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .stroke(Color.sand8, lineWidth: 1)
                        .frame(width: 20, height: 20)

                    if isSelected {
                        Circle()
                            .fill(Color.selectionOrange)
                            .frame(width: 12, height: 12)
                    }
                }
                .frame(width: 24, height: 24)

                Text(label)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Document Language

private enum DocumentLanguage {
    case english
    case arabic
}

// MARK: - Flow Layout

private struct DocumentFlowLayout: Layout {
    var spacing: CGFloat = 12

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let result = arrange(in: proposal)( subviews)
        return result.size
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let result = arrange(in: proposal)(subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(
                    x: bounds.minX + position.x,
                    y: bounds.minY + position.y
                ),
                proposal: .unspecified
            )
        }
    }

    private func arrange(
        in proposal: ProposedViewSize
    ) -> (Subviews) -> (size: CGSize, positions: [CGPoint]) {
        { subviews in
            let maxWidth = proposal.width ?? .infinity
            var positions: [CGPoint] = []
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var rowHeight: CGFloat = 0
            var totalHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if currentX + size.width > maxWidth, currentX > 0 {
                    currentX = 0
                    currentY += rowHeight + spacing
                    rowHeight = 0
                }
                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += size.width + spacing
                rowHeight = max(rowHeight, size.height)
                totalHeight = max(totalHeight, currentY + size.height)
            }

            return (CGSize(width: maxWidth, height: totalHeight), positions)
        }
    }
}

// MARK: - Map Popup View

struct PropertyDetailMapPopupView: View {
    let propertyCard: PropertyCardModel
    let sharedMapView: MTMapView
    let onClose: () -> Void
    let onNavigateToProperty: (PropertyCardModel) -> Void

    var body: some View {
        PropertyDetailMapView(
            propertyCard: propertyCard,
            mapView: sharedMapView,
            allProperties: [],
            onClose: onClose,
            onNavigateToProperty: onNavigateToProperty
        )
        .background(Color.white)
        .cornerRadius(16)
        .shadow(radius: 20)
        .padding(20)
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
