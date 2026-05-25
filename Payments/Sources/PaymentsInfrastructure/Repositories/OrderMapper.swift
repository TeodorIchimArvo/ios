import CommonDomain
import Foundation
import Networking
import PaymentsDomain

enum OrderMapper {
    static func toDomain(_ dto: OrderDetailedDto) -> Order {
        Order(
            id: dto.id,
            state: mapState(dto.state),
            originalAmount: Amount(minorUnits: dto.originalAmount.minorAmount, currency: dto.originalAmount.currency),
            amount: Amount(minorUnits: dto.amount.minorAmount, currency: dto.amount.currency),
            expiresAt: dto.expiresAt,
            investments: dto.investments.map(toInvestment)
        )
    }

    private static func mapState(_ state: BackendOrderState) -> OrderState {
        switch state {
        case .pending: return .pending
        case .completed: return .completed
        case .cancelled: return .cancelled
        }
    }

    private static func toInvestment(_ dto: InvestmentDetailedDto) -> OrderInvestment {
        OrderInvestment(
            id: dto.id,
            propertyId: dto.property.id,
            propertyTitle: dto.property.title,
            amount: Amount(minorUnits: dto.amount.minorAmount, currency: dto.amount.currency),
            shares: dto.investedShares
        )
    }
}
