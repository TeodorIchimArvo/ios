import Foundation

/// How a transaction should be presented visually, independent of its
/// precise backend type. Drives the icon-chip colour/glyph in the UI.
public enum WalletTransactionVisualCategory: Hashable, Sendable {
    case inflow
    case outflow
    case investment
}
