//
//  FeatureFlags.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation

// MARK: - Feature Flags Manager
@MainActor
class FeatureFlags: ObservableObject {
    static let shared = FeatureFlags()
    
    private init() {
        // MapTiler is now the only map provider
    }

    #if DEBUG
    /// When true, the checkout flow uses an in-memory mock repository instead
    /// of hitting the backend — lets the UI be exercised end-to-end with
    /// locally-seeded cart data. DEBUG-only.
    var useMockCheckout: Bool = true
    #endif
}
