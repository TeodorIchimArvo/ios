//
//  Toast.swift
//  DesignSystem
//

import Foundation

/// Lightweight, dismissable status banner shown by `ToastPresenter`.
///
/// `Style` controls both the visual layout and which fields are read:
/// - `.success` / `.failure` render a white card with title + message and a
///   tinted icon.
/// - `.info` renders a dark capsule. `title` is ignored.
///
/// `Toast` carries raw strings — callers are responsible for localization.
/// DesignSystem deliberately does not depend on any app-level `.strings`
/// bundle.
public struct Toast: Identifiable, Equatable {
    public enum Style: Equatable {
        case success
        case failure
        case info
    }

    public let id: UUID
    public let title: String?
    public let message: String
    public let style: Style
    public let duration: TimeInterval

    public init(
        id: UUID = UUID(),
        title: String? = nil,
        message: String,
        style: Style,
        duration: TimeInterval = 5
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.style = style
        self.duration = duration
    }
}

public extension Toast {
    /// Title + message card with a green tick.
    static func success(title: String, message: String, duration: TimeInterval = 5) -> Toast {
        Toast(title: title, message: message, style: .success, duration: duration)
    }

    /// Title + message card with a red exclamation.
    static func failure(title: String, message: String, duration: TimeInterval = 5) -> Toast {
        Toast(title: title, message: message, style: .failure, duration: duration)
    }

    /// Dark capsule for short acknowledgements ("Coming soon", "Copied").
    static func info(message: String, duration: TimeInterval = 3) -> Toast {
        Toast(message: message, style: .info, duration: duration)
    }
}
