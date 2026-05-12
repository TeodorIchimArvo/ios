import Foundation

public protocol ListSavedCardsUseCase: Sendable {
    func execute() async throws -> [SavedCard]
}

public struct DefaultListSavedCardsUseCase: ListSavedCardsUseCase {
    private let repository: SavedCardRepository

    public init(repository: SavedCardRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [SavedCard] {
        try await repository.list()
    }
}
