//
//  ViewedPropertiesManager.swift
//  Arvo
//
//  Created by Farid Shabonov on 09.11.2025.
//

import Foundation
import SwiftUI

/// Manages which properties have been viewed by the user
/// Stores viewed property IDs persistently using AppStorage
@MainActor
public class ViewedPropertiesManager: ObservableObject {
    public static let shared = ViewedPropertiesManager()
    
    @AppStorage("viewedPropertyIds") private var viewedIdsString: String = ""
    
    private init() {}
    
    /// Get the set of viewed property IDs
    private var viewedIds: Set<String> {
        get {
            guard !viewedIdsString.isEmpty else { return Set() }
            return Set(viewedIdsString.split(separator: ",").map(String.init))
        }
        set {
            viewedIdsString = newValue.isEmpty ? "" : newValue.joined(separator: ",")
        }
    }
    
    /// Mark a property as viewed
    /// - Parameter propertyId: The UUID of the property to mark as viewed
    public func markAsViewed(propertyId: UUID) {
        var ids = viewedIds
        ids.insert(propertyId.uuidString)
        viewedIds = ids
    }
    
    /// Check if a property has been viewed
    /// - Parameters:
    ///   - propertyId: The UUID of the property to check
    ///   - backendViewed: Optional backend viewed status (takes precedence if provided)
    /// - Returns: `true` if the property has been viewed, `false` otherwise
    public func isViewed(propertyId: UUID, backendViewed: Bool? = nil) -> Bool {
        // Backend status takes precedence
        if let backendViewed = backendViewed {
            return backendViewed
        }
        // Fallback to local storage
        return viewedIds.contains(propertyId.uuidString)
    }
    
    /// Merge backend viewed status with local storage
    /// Backend status takes precedence, but local changes are preserved for future sync
    /// - Parameter backendViewedIds: Set of UUIDs that are marked as viewed in the backend
    public func mergeBackendViewedStatus(_ backendViewedIds: Set<UUID>) {
        var merged = viewedIds
        // Add all backend viewed IDs to local storage
        for id in backendViewedIds {
            merged.insert(id.uuidString)
        }
        viewedIds = merged
    }
    
    /// Clear all viewed properties (useful for testing or reset)
    public func clearAll() {
        viewedIds = Set()
    }
}

