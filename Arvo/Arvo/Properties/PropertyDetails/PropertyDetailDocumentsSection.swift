// MARK: - Documents Section

import DesignSystem
import MapTilerSDK
import SwiftUI

// MARK: - Document Language (Local override for selection logic)

private enum LocalDocumentLanguage {
    case english
    case arabic
}

struct PropertyDetailDocumentsSection: View {
    let documents: [PropertyDocument]

    @State private var selectedLanguage: LocalDocumentLanguage = .english

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection

            if !documents.isEmpty {
                documentPills
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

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

    // MARK: - Document Pills

    private var documentPills: some View {
        FlowLayout(spacing: 8) {
            ForEach(documents) { document in
                Button {
                    // TODO: Open document
                    print("Opening \(document.title)")
                } label: {
                    HStack(spacing: 6) {
                        Text(document.title)
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundStyle(Color.textVeryDarkGray)

                        Image(systemName: "doc.text")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.textVeryDarkGray)
                    }
                    .padding(.horizontal, 16)
                    .frame(maxHeight: 36)
                    .padding(.vertical, 8)
                    .background(Color.cardFillMedium)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.cardOutlineBright, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Language Radio

    private func languageRadio(label: String, language: LocalDocumentLanguage) -> some View {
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
