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
    /// - Parameter propertyId: The UUID of the property to check
    /// - Returns: `true` if the property has been viewed, `false` otherwise
    public func isViewed(propertyId: UUID) -> Bool {
        viewedIds.contains(propertyId.uuidString)
    }
    
    /// Clear all viewed properties (useful for testing or reset)
    public func clearAll() {
        viewedIds = Set()
    }
}

