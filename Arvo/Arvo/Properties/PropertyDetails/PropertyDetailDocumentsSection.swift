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
    @Binding var isExpanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ExpandableCard(
                title: "Property Documents",
                icon: Image(systemName: "doc.text"),
                isExpanded: $isExpanded
            ) {
                VStack(spacing: 12) {
                    ForEach(documents, id: \.id) { document in
                        DocumentRow(
                            icon: documentIcon(for: document.type),
                            title: document.title,
                            subtitle: document.subtitle
                        ) {
                            print("Viewing document: \(document.title)")
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    private func documentIcon(for type: PropertyDocument.DocumentType) -> Image {
        switch type {
        case .ownership:
            return Image(systemName: "doc.text.fill")
        case .valuation:
            return Image(systemName: "chart.bar.doc.horizontal.fill")
        case .inspection:
            return Image(systemName: "checkmark.seal.fill")
        case .legal:
            return Image(systemName: "scale.3d")
        case .financial:
            return Image(systemName: "dollarsign.circle.fill")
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
