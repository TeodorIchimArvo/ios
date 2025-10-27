//
//  FontRegistration.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 26.01.2025.
//

import Foundation
import CoreText
import UIKit

/// Helper class to register custom fonts from the Design System package
public class FontRegistration {
    private static var registrationAttempted = false

    /// Registers all custom fonts from the Design System
    public static func registerFonts() {
        // Check if fonts are actually accessible
        if areFontsAccessible() && registrationAttempted {
            #if DEBUG
            print("✅ Fonts already registered and accessible")
            #endif
            return
        }

        registrationAttempted = true

        #if DEBUG
        print("🔄 Registering Blinker fonts...")
        #endif

        let fontNames = [
            "Blinker-Regular",
            "Blinker-Light",
            "Blinker-SemiBold",
            "Blinker-Bold"
        ]

        for fontName in fontNames {
            registerFont(named: fontName, withExtension: "ttf")
        }

        #if DEBUG
        // Verify registration
        if areFontsAccessible() {
            print("✅ All Blinker fonts registered successfully")
        } else {
            print("❌ Font registration failed - fonts not accessible")
            print("   Available fonts in family 'Blinker': \(UIFont.fontNames(forFamilyName: "Blinker"))")
        }
        #endif
    }

    /// Check if Blinker fonts are actually accessible
    private static func areFontsAccessible() -> Bool {
        let testFonts = ["Blinker-Regular", "Blinker-Light", "Blinker-SemiBold", "Blinker-Bold"]
        return testFonts.allSatisfy { UIFont(name: $0, size: 12) != nil }
    }

    /// Registers a single font file
    private static func registerFont(named fontName: String, withExtension fontExtension: String) {
        #if DEBUG
        print("  Attempting to register: \(fontName).\(fontExtension)")
        #endif

        // Try to find font in bundle (SPM flattens directory structure, so no subdirectory)
        guard let fontURL = Bundle.module.url(
            forResource: fontName,
            withExtension: fontExtension
        ) else {
            #if DEBUG
            print("    ❌ Font file not found in bundle")
            print("    Bundle path: \(Bundle.module.bundlePath)")
            if let resourcePath = Bundle.module.resourcePath {
                print("    Resource path: \(resourcePath)")
            }
            #endif
            return
        }

        #if DEBUG
        print("    ✓ Found at: \(fontURL.path)")
        #endif

        guard let fontDataProvider = CGDataProvider(url: fontURL as CFURL) else {
            #if DEBUG
            print("    ❌ Failed to create data provider")
            #endif
            return
        }

        guard let font = CGFont(fontDataProvider) else {
            #if DEBUG
            print("    ❌ Failed to create CGFont")
            #endif
            return
        }

        #if DEBUG
        if let postScriptName = font.postScriptName {
            print("    PostScript name: \(postScriptName)")
        }
        #endif

        // Register font with CoreText
        var error: Unmanaged<CFError>?
        let success = CTFontManagerRegisterGraphicsFont(font, &error)

        #if DEBUG
        if success {
            print("    ✅ Registered successfully")
        } else {
            if let error = error?.takeRetainedValue() {
                let errorDescription = CFErrorCopyDescription(error) as String? ?? "Unknown error"
                print("    ❌ Registration failed: \(errorDescription)")
            }
        }
        #endif

        // Release error if present
        error?.release()
    }
}
