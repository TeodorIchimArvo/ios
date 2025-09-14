//
//  PopupContainer.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 11.09.2025.
//
import SwiftUI

// MARK: - Blur Intensity Configuration
public enum BlurIntensity {
    case standard
    case light
    case medium
    case heavy
    case ultraHeavy

    var material: Material {
        switch self {
        case .standard:
            return .regularMaterial
        case .light:
            return .ultraThinMaterial
        case .medium:
            return .regularMaterial
        case .heavy:
            return .thickMaterial
        case .ultraHeavy:
            return .ultraThickMaterial
        }
    }
}

// MARK: - Popup Container View Modifier
struct PopupContainerModifier<PopupContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let blurIntensity: BlurIntensity
    let dismissOnTapOutside: Bool
    let onDismiss: (() -> Void)?
    let popupContent: () -> PopupContent

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    // Background blur layer
                    Rectangle()
                        .fill(blurIntensity.material)
                        .ignoresSafeArea(.all)
                        .onTapGesture {
                            if dismissOnTapOutside {
                                dismissPopup()
                            }
                        }
                        .transition(.opacity)

                    // Popup content
                    popupContent()
                        .scaleEffect(isPresented ? 1.0 : 0.8)
                        .opacity(isPresented ? 1.0 : 0.0)
                        .transition(
                            .asymmetric(
                                insertion: .scale(scale: 0.8).combined(with: .opacity),
                                removal: .scale(scale: 0.8).combined(with: .opacity)
                            )
                        )
                        .animation(.easeInOut(duration: 0.3), value: isPresented)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: isPresented)
            .onChange(of: isPresented) { _, newValue in
                guard !newValue else { return }
                onDismiss?()
            }
    }

    private func dismissPopup() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isPresented = false
        }
    }
}

// MARK: - Preview
#Preview("Material Popup") {
    SimplePopupPreview()
}

struct SimplePopupPreview: View {
    @State private var showDismissablePopup = false
    @State private var showNonDismissablePopup = false
    @State private var selectedBlurIntensity: BlurIntensity = .standard

    var body: some View {
        VStack(spacing: 30) {
            // Header
            Text("PopupContainer Demo")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Using the new .popup() modifier")
                .font(.headline)
                .foregroundStyle(.secondary)

            // Blur intensity picker
            VStack(alignment: .leading, spacing: 10) {
                Text("Blur Intensity:")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Picker("Blur Intensity", selection: $selectedBlurIntensity) {
                    Text("Standard").tag(BlurIntensity.standard)
                    Text("Light").tag(BlurIntensity.light)
                    Text("Medium").tag(BlurIntensity.medium)
                    Text("Heavy").tag(BlurIntensity.heavy)
                    Text("Ultra Heavy").tag(BlurIntensity.ultraHeavy)
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)

            // Demo buttons
            VStack(spacing: 20) {
                Button("Show Dismissable Popup") {
                    showDismissablePopup = true
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button("Show Non-Dismissable Popup") {
                    showNonDismissablePopup = true
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            Spacer()

            // Background decoration
            LinearGradient(
                colors: [.blue.opacity(0.3), .purple.opacity(0.3), .pink.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 200)
            .cornerRadius(20)
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        // Using the new .popup() modifier - no ZStack needed!
        .popup(
            isPresented: $showDismissablePopup,
            blurIntensity: selectedBlurIntensity,
            dismissOnTapOutside: true,
            onDismiss: {
                print("Dismissable popup dismissed")
            }
        ) {
            popupContentView(
                title: "Dismissable Popup",
                message: "Tap outside or the close button to dismiss",
                isPresented: $showDismissablePopup
            )
        }
        .popup(
            isPresented: $showNonDismissablePopup,
            blurIntensity: .heavy,
            dismissOnTapOutside: false
        ) {
            popupContentView(
                title: "Non-Dismissable Popup",
                message: "You must tap the close button to dismiss",
                isPresented: $showNonDismissablePopup
            )
        }
    }

    private func popupContentView(title: String, message: String, isPresented: Binding<Bool>)
        -> some View
    {
        VStack(spacing: 20) {
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)

            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("Close") {
                isPresented.wrappedValue = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(30)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(40)
        .shadow(radius: 20)
    }
}
