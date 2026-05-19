import Foundation
import PaymentsInfrastructure

/// Contract for any ViewModel that drives the Tap card form rendered by
/// `AddCardView`. Concrete conformers decide which use case `submit` runs
/// (e.g. `AddSavedCardUseCase` for the Manage flow, `MakeDepositUseCase`
/// for the deposit flow), which keeps `AddCardView` free of flow-specific
/// branching like the previous `onSubmit` closure injection.
@MainActor
protocol PayWithCardFormViewModel: ObservableObject {
    var coordinator: TapCardSwiftUICoordinator { get }
    var configDict: [String: Any]? { get }
    var formIsValid: Bool { get }
    var formHeight: CGFloat { get }
    /// `true` once the Tap SDK reports its card form has finished rendering
    /// (`onReady`). Until then `AddCardView` shows a redacted placeholder so
    /// the user isn't staring at an empty area before Tap's own loader appears.
    var isFormReady: Bool { get }
    var isSubmitting: Bool { get }
    var errorMessage: String? { get set }
    var primaryActionTitle: String { get }
    var submittingActionTitle: String { get }
    var showSaveToggle: Bool { get }
    /// State of the "Save card for future payments" checkbox. Owned by the
    /// VM so the parent sheet can read it after `submit()` resolves and pass
    /// it through to the deposit/checkout selection.
    var saveForLater: Bool { get set }

    func prepare() async
    func submit() async
    func cancel()
}
