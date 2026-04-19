# Feature Templates

## ViewModel Protocol

```swift
import Foundation

protocol {FeatureName}ViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var errorMessage: String? { get }
    // Domain-specific published properties

    func loadData() async
}
```

## ViewModel Implementation

```swift
import Foundation
import SwiftUI
import Networking

@MainActor
final class {FeatureName}ViewModel: {FeatureName}ViewModelProtocol {

    // MARK: - Published Properties

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Private Properties

    // MARK: - Initialization

    init() {
        Task { await loadData() }
    }

    // MARK: - Public Methods

    func loadData() async {
        isLoading = true
        defer { isLoading = false }

        do {
            // Load via service
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Private Methods
}
```

## View

```swift
import SwiftUI
import DesignSystem

struct {FeatureName}View<ViewModel: {FeatureName}ViewModelProtocol>: View {

    @StateObject private var viewModel: ViewModel

    init(viewModel: ViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        // Use DesignSystem components
    }
}
```
