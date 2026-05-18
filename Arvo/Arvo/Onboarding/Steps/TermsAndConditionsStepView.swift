//
//  TermsAndConditionsStepView.swift
//  Arvo
//

import SwiftUI
import DesignSystem
import Networking

struct TermsAndConditionsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var termsContent: String = ""
    @State private var isLoadingContent: Bool = false
    @State private var hasScrolledToBottom: Bool = false
    @State private var contentHeight: CGFloat = 0
    @State private var scrollViewHeight: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            iconBadge

            ZStack(alignment: .bottom) {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        Text(termsContent.isEmpty ? placeholderContent : termsContent)
                            .font(.blinker(size: 14))
                            .foregroundColor(KYCColors.sand4)
                            .lineSpacing(4)
                            .padding(16)
                            .background(
                                GeometryReader { geo in
                                    Color.clear
                                        .preference(key: HeightKey.self, value: geo.size.height)
                                        .onChange(of: geo.frame(in: .named("termsScroll")).maxY) { _, maxY in
                                            updateScrolledToBottom(maxY: maxY)
                                        }
                                }
                            )
                            .id("termsTop")
                    }
                    .coordinateSpace(name: "termsScroll")
                    .background(KYCColors.cardFillMedium)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(KYCColors.cardOutline1, lineWidth: 1))
                    .background(GeometryReader { geo in
                        Color.clear.onAppear { scrollViewHeight = geo.size.height }
                            .onChange(of: geo.size.height) { _, new in scrollViewHeight = new }
                    })
                    .onPreferenceChange(HeightKey.self) { contentHeight = $0 }
                }

                if !hasScrolledToBottom {
                    HStack(spacing: 4) {
                        Spacer()
                        Text("Scroll To The Bottom")
                            .font(.blinker(size: 12))
                            .foregroundColor(KYCColors.sand5)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(KYCColors.sand5)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 6)
                }
            }
            .frame(maxHeight: 380)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
            }
        }
        .onAppear {
            Task { await loadTerms() }
        }
    }

    private var iconBadge: some View {
        ZStack {
            Circle()
                .fill(KYCColors.infoLighter)
                .frame(width: 40, height: 40)
            Image(systemName: "doc.text.fill")
                .font(.system(size: 16))
                .foregroundColor(KYCColors.infoBase)
        }
    }

    private func updateScrolledToBottom(maxY: CGFloat) {
        guard !hasScrolledToBottom else { return }
        guard contentHeight > 0, scrollViewHeight > 0 else { return }
        if maxY <= scrollViewHeight + 30 {
            hasScrolledToBottom = true
            viewModel.updateUserData(\.termsAccepted, value: true)
        }
    }

    @MainActor
    private func loadTerms() async {
        isLoadingContent = true
        defer { isLoadingContent = false }
        do {
            let terms = try await EdgeFunctionsService.shared.getCurrentTerms()
            guard let url = URL(string: terms.contentUrl) else {
                termsContent = placeholderContent
                return
            }
            let (data, _) = try await URLSession.shared.data(from: url)
            termsContent = String(data: data, encoding: .utf8) ?? placeholderContent
        } catch {
            print("⚠️ Failed to load terms content: \(error.localizedDescription)")
            termsContent = placeholderContent
        }
    }

    private var placeholderContent: String {
        "Loading the current Terms and Conditions…"
    }
}

private struct HeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
