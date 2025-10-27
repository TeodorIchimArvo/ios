//
//  Font+DesignSystem.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 26.01.2025.
//

import SwiftUI

public extension Font {
    // MARK: - Blinker Font Family

    /// Ensures fonts are registered before first use
    private static func ensureFontsRegistered() {
        FontRegistration.registerFonts()
    }

    /// Blinker font with regular weight
    /// - Parameter size: The font size in points
    /// - Returns: A Font configured with Blinker Regular
    static func blinker(size: CGFloat) -> Font {
        ensureFontsRegistered()

        if UIFont(name: "Blinker-Regular", size: size) != nil {
            return .custom("Blinker-Regular", size: size)
        }
        #if DEBUG
        print("⚠️ Blinker-Regular not found, using system font")
        #endif
        return .system(size: size)
    }

    /// Blinker font with light weight
    /// - Parameter size: The font size in points
    /// - Returns: A Font configured with Blinker Light
    static func blinkerLight(size: CGFloat) -> Font {
        ensureFontsRegistered()

        if UIFont(name: "Blinker-Light", size: size) != nil {
            return .custom("Blinker-Light", size: size)
        }
        #if DEBUG
        print("⚠️ Blinker-Light not found, using system font")
        #endif
        return .system(size: size, weight: .light)
    }

    /// Blinker font with semi-bold weight
    /// - Parameter size: The font size in points
    /// - Returns: A Font configured with Blinker SemiBold
    static func blinkerSemiBold(size: CGFloat) -> Font {
        ensureFontsRegistered()

        if UIFont(name: "Blinker-SemiBold", size: size) != nil {
            return .custom("Blinker-SemiBold", size: size)
        }
        #if DEBUG
        print("⚠️ Blinker-SemiBold not found, using system font")
        #endif
        return .system(size: size, weight: .semibold)
    }

    /// Blinker font with bold weight
    /// - Parameter size: The font size in points
    /// - Returns: A Font configured with Blinker Bold
    static func blinkerBold(size: CGFloat) -> Font {
        ensureFontsRegistered()

        if UIFont(name: "Blinker-Bold", size: size) != nil {
            return .custom("Blinker-Bold", size: size)
        }
        #if DEBUG
        print("⚠️ Blinker-Bold not found, using system font")
        #endif
        return .system(size: size, weight: .bold)
    }
}

// MARK: - UIFont Extension (for UIKit interoperability)
public extension UIFont {
    // MARK: - Blinker Font Family

    /// Ensures fonts are registered before first use
    private static func ensureFontsRegistered() {
        FontRegistration.registerFonts()
    }

    /// Blinker font with regular weight (UIKit)
    /// - Parameter size: The font size in points
    /// - Returns: A UIFont configured with Blinker Regular, or system font as fallback
    static func blinker(size: CGFloat) -> UIFont {
        ensureFontsRegistered()
        return UIFont(name: "Blinker-Regular", size: size) ?? .systemFont(ofSize: size)
    }

    /// Blinker font with light weight (UIKit)
    /// - Parameter size: The font size in points
    /// - Returns: A UIFont configured with Blinker Light, or system font as fallback
    static func blinkerLight(size: CGFloat) -> UIFont {
        ensureFontsRegistered()
        return UIFont(name: "Blinker-Light", size: size) ?? .systemFont(ofSize: size, weight: .light)
    }

    /// Blinker font with semi-bold weight (UIKit)
    /// - Parameter size: The font size in points
    /// - Returns: A UIFont configured with Blinker SemiBold, or system font as fallback
    static func blinkerSemiBold(size: CGFloat) -> UIFont {
        ensureFontsRegistered()
        return UIFont(name: "Blinker-SemiBold", size: size) ?? .systemFont(ofSize: size, weight: .semibold)
    }

    /// Blinker font with bold weight (UIKit)
    /// - Parameter size: The font size in points
    /// - Returns: A UIFont configured with Blinker Bold, or system font as fallback
    static func blinkerBold(size: CGFloat) -> UIFont {
        ensureFontsRegistered()
        return UIFont(name: "Blinker-Bold", size: size) ?? .systemFont(ofSize: size, weight: .bold)
    }
}
