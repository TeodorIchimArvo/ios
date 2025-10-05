//
//  DebugManager.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import SwiftUI

/// Debug manager for controlling debug features
@MainActor
public class DebugManager: ObservableObject {
    public static let shared = DebugManager()
    
    @Published public var isDebugModeEnabled: Bool = false
    @Published public var showDebugControls: Bool = false
    
    private init() {
        // Enable debug mode in debug builds
        #if DEBUG
        isDebugModeEnabled = true
        #endif
    }
    
    /// Toggle debug controls visibility
    public func toggleDebugControls() {
        showDebugControls.toggle()
    }
    
    /// Check if debug features should be shown
    public var shouldShowDebugFeatures: Bool {
        return isDebugModeEnabled && showDebugControls
    }
}
