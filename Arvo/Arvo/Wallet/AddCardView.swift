//
//  AddCardView.swift
//  Arvo
//

import DesignSystem
import PaymentsDomain
import PaymentsInfrastructure
import SwiftUI

/// Card-add screen. Card form fields are rendered by the Tap SDK's
/// `TapCardView` (PCI scope-out) — this view only owns the surrounding
/// chrome, the save-card toggle, and the action button. Behavior
/// (which use case fires on submit, whether the toggle shows, button
/// title) is supplied entirely by the conforming `PayWithCardFormViewModel`.
struct AddCardView<VM: PayWithCardFormViewModel>: View {
    @Environment(\.dismiss) private var dismiss

    /// ViewModel is owned by the parent sheet (so `.prepare()` can prewarm
    /// the SDK before the user navigates to AddCard) and passed in via init.
    @ObservedObject private var viewModel: VM

    /// Optional back-action override. When supplied, the back button calls
    /// this closure instead of dismissing the surrounding sheet — used by
    /// the in-sheet swap router so "back" returns to ChoosePaymentView.
    private let onBack: (() -> Void)?

    init(viewModel: VM, onBack: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.onBack = onBack
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            VStack(spacing: 16) {
                tapCardSection
                buttonsSection
            }
            .padding(.top, 16)
            .padding(.bottom, 16)
            .background(Color.white)
            .cornerRadius(20)
            .padding(12)
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
        .task { await viewModel.prepare() }
        .alert("Error", isPresented: errorAlertBinding) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onDisappear { viewModel.cancel() }
        // Without this, SwiftUI's default keyboard avoidance inflates the VStack
        // frame, which propagates through `preferredContentSize` to the resizable
        // sheet's detent — making the sheet much taller than the form.
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var header: some View {
        HStack(spacing: 8) {
            CircledButton(type: .back) { handleBack() }
            Text("Add a Card")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            Spacer()
        }
        .padding(16)
    }

    @ViewBuilder
    private var tapCardSection: some View {
        ZStack {
            // Mounted as soon as the config is ready so the SDK starts
            // initializing underneath the skeleton. Kept at opacity 0 (not
            // removed) until `onReady` fires, otherwise the WKWebView never
            // loads and `isFormReady` would stay false forever.
            if let configDict = viewModel.configDict {
                TapCardSwiftUIView(configDict: configDict, coordinator: viewModel.coordinator)
                    .frame(maxWidth: .infinity)
                    .frame(height: viewModel.formHeight)
                    .opacity(viewModel.isFormReady ? 1 : 0)
            }
            if !viewModel.isFormReady {
                TapCardFormSkeleton()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isFormReady)
    }

    private var buttonsSection: some View {
        VStack(spacing: 16) {
            if viewModel.showSaveToggle {
                Checkbox(isChecked: saveForLaterBinding, label: "Save card for future payments")
            }
            PrimaryButton(
                title: viewModel.isSubmitting ? viewModel.submittingActionTitle : viewModel.primaryActionTitle,
                style: .primary,
                state: viewModel.formIsValid && !viewModel.isSubmitting ? .normal : .disabled,
                widthMode: .fullWidth,
                action: { Task { await viewModel.submit() } }
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }

    private func handleBack() {
        if let onBack {
            onBack()
        } else {
            dismiss()
        }
    }

    private var errorAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }

    private var saveForLaterBinding: Binding<Bool> {
        Binding(
            get: { viewModel.saveForLater },
            set: { viewModel.saveForLater = $0 }
        )
    }
}

/// Redacted placeholder shown while the Tap SDK card form initializes. Tap
/// takes a moment before even its own loading indicator appears, so this
/// fills the gap with a single pulsing 44pt bar standing in for the whole
/// form (intentionally not a per-field mock — the Tap form appears quickly).
private struct TapCardFormSkeleton: View {
    @State private var isDimmed = false

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(hex: "#F0F0F0"))
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .opacity(isDimmed ? 0.45 : 1)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    isDimmed = true
                }
            }
            .accessibilityLabel("Loading card form")
    }
}
