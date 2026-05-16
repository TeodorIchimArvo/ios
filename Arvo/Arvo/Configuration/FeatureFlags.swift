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
}
