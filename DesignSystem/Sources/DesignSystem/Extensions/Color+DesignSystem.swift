//
//  Color+DesignSystem.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//
//  NOTE: Never use Color(hex:) directly in components. Add new colors to this extension instead.

import SwiftUI

extension Color {
    /// Primary orange color from the design system
    public static let primaryOrange = Color(.primaryOrange)

    /// Secondary gray color from the design system
    public static let secondaryGray = Color(.secondaryGray)

    /// Dark gray color from the design system
    public static let darkGray = Color(.darkGray)

    /// Button dark gray color from the design system
    public static let buttonDarkGray = Color(.buttonDarkGray)
    public static let sand2 = Color(.sand2)

    /// Filter light gray color from the design system
    public static let filterLightGray = Color(.filterLightGray)

    /// Filter border gray color from the design system
    public static let filterBorderGray = Color(.filterBorderGray)

    /// Filter green color from the design system
    public static let filterGreen = Color(.filterGreen)

    /// Filter brown color from the design system
    public static let filterBrown = Color(.filterBrown)

    /// Filter teal color from the design system
    public static let filterTeal = Color(.filterTeal)

    /// Timeline date gray color from the design system
    public static let timelineDateGray = Color(.timelineDateGray)

    /// Destructive red color from the design system
    public static let destructiveRed = Color(.destructiveRed)

    /// Sand5 color from the design system
    public static let sand5 = Color(.sand5)

    /// Secondary green2 color from the design system
    public static let secondaryGreen2 = Color(.secondaryGreen2)

    /// Secondary green4 color from the design system
    public static let secondaryGreen4 = Color(.secondaryGreen4)

    /// Card outline color from the design system
    public static let cardOutline = Color(.cardOutline)

    /// Card fill medium color from the design system
    public static let cardFillMedium = Color(.cardFillMedium)

    /// UI background color from the design system (#F4F4F1)
    public static let uiBackground = Color(.uiBackground)

    // MARK: - Text Colors

    /// Very dark gray text color from the design system (#333333)
    public static let textDarkGray = Color(hex: "333333")

    /// Medium gray text color from the design system (#888888)
    public static let textMediumGray = Color(hex: "888888")

    /// Very dark gray text color from the design system (#252322)
    public static let textVeryDarkGray = Color(hex: "252322")

    /// Dark brown-gray text color from the design system (#4C4744)
    public static let textDarkBrownGray = Color(hex: "4C4744")

    /// Medium gray text color from the design system (#757575)
    public static let textMediumGrayAlt = Color(hex: "757575")

    // MARK: - Background Colors

    /// Light gray background color for tags and badges (#F0F0F0)
    public static let tagBackgroundGray = Color(hex: "F0F0F0")

    /// Very light beige background color for cards (#FBFBF9)
    public static let cardBackgroundLight = Color(hex: "FBFBF9")

    /// Light gray background color (#F5F5F5)
    public static let backgroundLightGray = Color(hex: "F5F5F5")

    // MARK: - Border Colors

    /// Light gray border color from the design system (#E5E5E5)
    public static let borderLightGray = Color(hex: "E5E5E5")

    // MARK: - Status Colors

    /// Light blue background for available status (#ADD8E6)
    public static let statusAvailableBlue = Color(hex: "ADD8E6")

    /// Light green background for success status (#E8F5E8)
    public static let statusSuccessLightGreen = Color(hex: "E8F5E8")

    /// Light orange background for warning status (#FFF4E6)
    public static let statusWarningLightOrange = Color(hex: "FFF4E6")

    /// Green color for success status (#4CAF50)
    public static let statusSuccessGreen = Color(hex: "4CAF50")

    /// Orange color for warning status (#FF9800)
    public static let statusWarningOrange = Color(hex: "FF9800")

    /// Green color for success status alternative (#87A533)
    public static let statusSuccessGreenAlt = Color(hex: "87A533")

    // MARK: - Tab Colors

    /// Light blue color for tabs (#C1DEE9)
    public static let tabBlue = Color(hex: "C1DEE9")

    /// Light yellow color for tabs (#EFEBBC)
    public static let tabYellow = Color(hex: "EFEBBC")

    /// Light green color for tabs (#D5E9C1)
    public static let tabGreen = Color(hex: "D5E9C1")

    // MARK: - Cart Colors

    /// Investment amount background color from the design system (#827B7766)
    public static let investmentAmountBackground = Color(hex: "827B7766")
}
