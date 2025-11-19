//
//  MapTilerLoggerWrapper.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation
@preconcurrency import MapTilerSDK

/// Thread-safe wrapper for MapTiler logger to resolve concurrency safety warnings
@MainActor
public final class MapTilerLoggerWrapper {
    public static let shared = MapTilerLoggerWrapper()
    
    private init() {}
    
    /// Log a message using the MapTiler logger in a thread-safe manner
    public func log(_ message: String, level: MTLogType = .info) {
        // Access the logger on the main actor to ensure thread safety
        MTLogger.log(message, type: level)
    }
}

// MARK: - Convenience Extensions
extension MapTilerLoggerWrapper {
    public func logInfo(_ message: String) {
        log(message, level: .info)
    }
    
    public func logWarning(_ message: String) {
        log(message, level: .warning)
    }
    
    public func logError(_ message: String) {
        log(message, level: .error)
    }
}
