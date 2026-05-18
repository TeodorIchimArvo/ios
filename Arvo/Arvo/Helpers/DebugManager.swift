//
//  DebugManager.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import SwiftUI

@MainActor
public class DebugManager: ObservableObject {
    public static let shared = DebugManager()

    @Published public var isDebugModeEnabled: Bool = false
    @Published public var showDebugControls: Bool = false

    private init() {
        #if DEBUG
        isDebugModeEnabled = true
        #endif
    }

    public func toggleDebugControls() {
        showDebugControls.toggle()
    }

    public var shouldShowDebugFeatures: Bool {
        return isDebugModeEnabled
    }
}
