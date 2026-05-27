import Foundation

/// Retrieves the user's milestones grouped into category buckets.
public protocol ListMilestonesUseCase: Sendable {

    /// Fetches every milestone and groups it by category.
    /// - Returns: A collection with the milestones bucketed and tier-sorted.
    /// - Throws: An error if the milestones cannot be loaded.
    func execute() async throws -> MilestoneCollection
}

/// Default `ListMilestonesUseCase` that fetches the flat milestone list and
/// groups it into per-category buckets sorted by tier.
public struct DefaultListMilestonesUseCase: ListMilestonesUseCase {

    // MARK: - Properties

    private let repository: MilestonesRepository

    // MARK: - Lifecycle

    /// Creates the use case.
    /// - Parameter repository: The repository that provides the milestones.
    public init(repository: MilestonesRepository) {
        self.repository = repository
    }

    // MARK: - Public Methods

    public func execute() async throws -> MilestoneCollection {
        let milestones = try await repository.listMilestones()
        return Self.group(milestones)
    }

    // MARK: - Private Methods

    /// Buckets the flat milestone list by category. Drives the partitioning
    /// from `MilestoneCategory.allCases` so a future case automatically lands
    /// in the resulting collection rather than being silently dropped.
    private static func group(_ milestones: [Milestone]) -> MilestoneCollection {
        var byCategory: [MilestoneCategory: [Milestone]] = [:]
        for category in MilestoneCategory.allCases {
            byCategory[category] = milestones
                .filter { $0.category == category }
                .sorted { $0.tier.rawValue < $1.tier.rawValue }
        }
        return MilestoneCollection(byCategory: byCategory)
    }
}
