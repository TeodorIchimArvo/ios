import SwiftUI
import DesignSystem

struct ForgotPasswordStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var email: String = ""
    @FocusState private var isEmailFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            TextInput(
                text: $viewModel.userData.email,
                placeholder: "Enter your email",
                validationType: .email,
                errorMessage: nil,
                onTextChange: { _ in }
            )
            .focused($isEmailFocused)
        }
    }
}
