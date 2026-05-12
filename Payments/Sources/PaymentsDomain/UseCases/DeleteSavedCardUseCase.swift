import Foundation

public protocol DeleteSavedCardUseCase: Sendable {
    func execute(id: UUID) async throws
}

public struct DefaultDeleteSavedCardUseCase: DeleteSavedCardUseCase {
    private let repository: SavedCardRepository

    public init(repository: SavedCardRepository) {
        self.repository = repository
    }

    public func execute(id: UUID) async throws {
        try await repository.delete(id: id)
    }
}
