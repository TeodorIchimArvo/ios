//
//  TransactionRowPresentation.swift
//  Arvo
//
//  Render-ready model for a single row in the order detail Transactions
//  section. Built by `OrderInvestmentDetailPresentation.make(from:)`.
//

import DesignSystem
import Foundation

struct TransactionRowPresentation: Identifiable {
    let id: UUID
    let title: String
    let dateText: String
    let amountValue: Double
    let statusPillText: String
    let statusPillStyle: StatusPill.Style
}
