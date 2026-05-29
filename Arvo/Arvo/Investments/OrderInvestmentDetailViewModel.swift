//
//  OrderInvestmentDetailViewModel.swift
//  Arvo
//
//  View model for the order/investment detail screen. Zero rewards-specific
//  types — reusable by any feature that needs to display an order. Mapping
//  lives in `OrderInvestmentDetailPresentation.make(from:)`.
//

import DesignSystem
import Foundation
import Networking

/// Drives `OrderInvestmentDetailView`. Has zero dependency on
/// rewards-specific types; suitable for any feature that pushes an order
/// detail screen onto the navigation stack.
@MainActor
final class OrderInvestmentDetailViewModel: ObservableObject {

    // MARK: - Published State

    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isCancelling: Bool = false
    @Published private(set) var loadError: String?
    @Published private(set) var cancelError: String?
    @Published private(set) var presentation: OrderInvestmentDetailPresentation?

    // MARK: - Dependencies

    private let service: OrderDetailServicePort
    private let orderId: UUID
    private let focusedInvestmentId: UUID?
    private let toastPresenter: ToastPresenter
    private let mapper = OrderInvestmentDetailPresentationMapper()

    // MARK: - Initialization

    /// Designated initializer — all dependencies explicit.
    init(
        service: OrderDetailServicePort,
        orderId: UUID,
        focusedInvestmentId: UUID? = nil,
        toastPresenter: ToastPresenter
    ) {
        self.service = service
        self.orderId = orderId
        self.focusedInvestmentId = focusedInvestmentId
        self.toastPresenter = toastPresenter
    }

    /// Convenience initializer — resolves the adapter from `.shared` in the
    /// signature default only. The type body never touches `.shared`.
    convenience init(
        orderId: UUID,
        focusedInvestmentId: UUID? = nil,
        edgeFunctionsService: EdgeFunctionsService = .shared,
        toastPresenter: ToastPresenter = .shared
    ) {
        self.init(
            service: EdgeFunctionsServiceOrderAdapter(service: edgeFunctionsService),
            orderId: orderId,
            focusedInvestmentId: focusedInvestmentId,
            toastPresenter: toastPresenter
        )
    }

    // MARK: - Public Methods

    /// Fetches the order and builds the presentation model. Call once
    /// from the view's `.task` modifier.
    func load() async {
        isLoading = true
        loadError = nil
        defer { isLoading = false }
        do {
            let dto = try await service.order(id: orderId)
            presentation = mapper.make(
                from: dto,
                focusedInvestmentId: focusedInvestmentId,
                wireDetails: service.wireDetails
            )
        } catch {
            guard !error.isTaskCancellation else { return }
            loadError = error.localizedDescription
        }
    }

    /// Cancels the primary (first or focused) investment in the order.
    /// Reloads on success; surfaces an error toast on failure.
    func cancelInvestment() async {
        guard let investmentId = presentation?.primaryInvestmentId else { return }
        isCancelling = true
        cancelError = nil
        defer { isCancelling = false }
        do {
            try await service.cancelInvestment(orderId: orderId, investmentId: investmentId)
            await load()
            toastPresenter.show(.success(
                title: NSLocalizedString("toast.success.title", comment: ""),
                message: NSLocalizedString("order.detail.toast.cancelled", comment: "")
            ))
        } catch {
            guard !error.isTaskCancellation else { return }
            cancelError = error.localizedDescription
            toastPresenter.show(.failure(
                title: NSLocalizedString("toast.failure.title", comment: ""),
                message: error.localizedDescription
            ))
        }
    }
}
