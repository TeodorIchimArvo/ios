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
    public static let sand6 = Color(.sand6)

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

    /// Sand 7 color from the design system (#AFA7A2)
    public static let sand7 = Color(.sand7)

    /// Secondary green2 color from the design system
    public static let secondaryGreen2 = Color(.secondaryGreen2)

    /// Secondary green4 color from the design system
    public static let secondaryGreen4 = Color(.secondaryGreen4)

    /// Secondary green5 color from the design system (#E7EDDD)
    public static let secondaryGreen5 = Color(.secondaryGreen5)

    /// Card outline color from the design system (#827B77)
    public static let cardOutline = Color(.cardOutline)

    /// Card outline bright color from the design system (#D9D9D9)
    public static let cardOutlineBright = Color(hex: "D9D9D9")

    /// Card fill medium color from the design system
    public static let cardFillMedium = Color(.cardFillMedium)

    /// UI background color from the design system (#F4F4F1)
    public static let uiBackground = Color(.uiBackground)

    // MARK: - Text Colors

    /// CoolGray/90 color from the design system (#21272A)
    public static let coolGray90 = Color(hex: "21272A")

    /// CoolGray/70 color from the design system (#4D5358)
    public static let coolGray70 = Color(hex: "4D5358")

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

    /// Light green background for the "Guaranteed" badge (#CDE49E)
    public static let guaranteedBadgeBackground = Color(hex: "cde49e")

    /// Olive green text color for the "Guaranteed" badge and date label (#617539)
    public static let guaranteedTextGreen = Color(hex: "617539")

    // MARK: - Tab Colors

    /// Light blue color for tabs (#C1DEE9)
    public static let tabBlue = Color(hex: "C1DEE9")

    /// Light yellow color for tabs (#EFEBBC)
    public static let tabYellow = Color(hex: "EFEBBC")

    /// Light green color for tabs (#D5E9C1)
    public static let tabGreen = Color(hex: "D5E9C1")

    // MARK: - State (Success)

    /// Light green background used behind success icons — matches figma
    /// `state/success/lighter` (#E7EDDD).
    public static let successLighter = Color(hex: "E7EDDD")

    /// Dark green used for the success-state icon glyph itself — matches
    /// figma `state/success/dark` (#5F8200). Pairs with `successLighter`.
    public static let successDark = Color(hex: "5F8200")

    // MARK: - State (Warning)

    /// Saturated orange used for warning/needs-attention icon glyphs —
    /// matches figma `state/warning/base` (#EE4F00). Same hue as
    /// `primaryOrange` but exposed under a state name so consumers don't
    /// reach for brand orange to express semantic warnings.
    public static let warningBase = Color(hex: "EE4F00")

    /// Peach tint used behind warning icons — matches figma
    /// `state/warning/lighter` (#FFE8D9). Pairs with `warningBase`.
    public static let warningLighter = Color(hex: "FFE8D9")

    /// Muted body-text colour, between `sand2` and `sand5`. Matches figma
    /// `text/sand-4` (#4C4744). Used for secondary text inside cards
    /// (toast messages, transaction subtitles).
    public static let sand4 = Color(hex: "4C4744")

    // MARK: - Alert / Notification (Information)

    /// Light blue background for information alerts — matches figma
    /// `state/information/lighter` (#EBF1FF).
    public static let alertInformationBackground = Color(hex: "EBF1FF")

    /// Body text colour inside information alerts — matches figma
    /// `text/strong-950` (#171717). Distinct from `textVeryDarkGray`
    /// (#252322) which the figma uses for primary surface text.
    public static let alertInformationText = Color(hex: "171717")

    /// Leading icon colour for information alerts (#1F66D9). The figma's
    /// alert component embeds the icon as a rasterised SVG so no token is
    /// surfaced for the fill — this token captures the colour explicitly
    /// so future alerts can reuse it.
    public static let alertInformationIcon = Color(hex: "1F66D9")

    // MARK: - Info Card Icon Colors

    /// Blue icon color for the Investment Strategy info card (#6DA4B9)
    public static let infoCardIconBlue = Color(hex: "6DA4B9")

    /// Gold icon color for the Financials info card (#A09D75)
    public static let infoCardIconGold = Color(hex: "A09D75")

    /// Green icon color for the Next Steps info card (#879D70)
    public static let infoCardIconGreen = Color(hex: "879D70")

    // MARK: - Cart Colors

    /// Investment amount background color from the design system (#827B7766)
    public static let investmentAmountBackground = Color(hex: "827B7766")

    // MARK: - Additional Colors

    /// Outline1 color from the design system (#827B77)
    public static let outline1 = Color(.outline1)

    /// Mortar2 color from the design system (#888886) — step badge background
    public static let mortar2 = Color(hex: "888886")

    /// Mortar3 color from the design system (#BFBFBA)
    public static let mortar3 = Color(.mortar3)

    /// Mortar4 color from the design system (#EFEFEF) — progress bar track
    public static let mortar4 = Color(hex: "EFEFEF")

    /// Sand8 color from the design system (#D6CFCC)
    public static let sand8 = Color(.sand8)

    /// Secondary red4 color from the design system (#B896A1)
    public static let secondaryRed4 = Color(.secondaryRed4)

    /// Selection orange color from the design system (#FF6E41)
    public static let selectionOrange = Color(.selectionOrange)

    /// Destructive burgundy color from the design system (#71354A)
    public static let destructiveBurgundy = Color(.destructiveBurgundy)

    /// Text very dark color from the design system (#131313)
    public static let textVeryDark = Color(.textVeryDark)

    /// Button background light color from the design system (#E5E5EA)
    public static let buttonBackgroundLight = Color(.buttonBackgroundLight)

    /// Icon light gray color from the design system (#8E8E93)
    public static let iconLightGray = Color(.iconLightGray)

    /// Text dark brown color from the design system (#353231)
    public static let textDarkBrown = Color(.textDarkBrown)

    /// WhatsApp green color from the design system (#25CF43)
    public static let whatsAppGreen = Color(.whatsAppGreen)

    // MARK: - Avatar Placeholder Colors

    /// Secondary orange4 color for avatar placeholders (#FFB796)
    public static let secondaryOrange4 = Color(hex: "FFB796")

    /// Secondary blue4 color for avatar placeholders (#9DCDE0)
    public static let secondaryBlue4 = Color(hex: "9DCDE0")

    /// Secondary yellow4 color for avatar placeholders (#FFECC0)
    public static let secondaryYellow4 = Color(hex: "FFECC0")

    /// Primary green color from the design system (#5F8200)
    public static let primaryGreen = Color(hex: "5F8200")

    /// Placeholder text brown color from the design system (#6A635F) — used
    /// for placeholder copy in wallet picker cells.
    public static let placeholderBrown = Color(hex: "6A635F")

    /// Primary brown color from the design system (#914621) — used for the
    /// Balanced investment strategy badge.
    public static let primaryBrown = Color(hex: "914621")

    // MARK: - Figma semantic tokens
    //
    // Named after the Figma design-token taxonomy (stroke/*, state/*,
    // text/*, bg/*) so code maps 1:1 to the handoff. Hexes that already
    // have an existing token above are reused rather than re-declared.

    /// Figma `stroke/soft-100` (#EBEBEB) — card / badge hairline borders.
    public static let strokeSoft100 = Color(hex: "EBEBEB")
    /// Figma `stroke/soft-200` (#D6CFCC) — bordered secondary buttons and
    /// vertical separators inside the property card specs row.
    public static let strokeSoft200 = Color(hex: "D6CFCC")
    /// Figma `state/away/lighter` (#FFFAEB) — pending badge background.
    public static let stateAwayLighter = Color(hex: "FFFAEB")
    /// Figma `state/away/dark` (#624C18) — pending badge text / dot.
    public static let stateAwayDark = Color(hex: "624C18")
    /// Figma `state/away/base` (#F6B51E) — amber dot for the "Awaiting Payment"
    /// funding pill (white chip + colored dot).
    public static let stateAwayBase = Color(hex: "F6B51E")
    /// Figma `state/verified/dark` (#005D82) — teal dot for the "Partially
    /// Funded" funding pill (white chip + colored dot).
    public static let stateVerifiedDark = Color(hex: "005D82")
    /// Figma `state/information/light` (#C0D5FF) — border of the wire-transfer
    /// details accordion card.
    public static let stateInformationLight = Color(hex: "C0D5FF")
    /// Figma `bg/weak-25` (#F9FAFC) — fill of the wire-transfer details
    /// accordion card.
    public static let bgWeak25 = Color(hex: "F9FAFC")
    /// Figma `text/strong-950` (#252322) — primary body / title text.
    public static let textStrong950 = Color(hex: "252322")
    /// Figma `text/sub-600` neutral (#5C5C5C) — neutral badge / secondary text.
    public static let textSub600 = Color(hex: "5C5C5C")
    /// Figma `text/soft-400` (#827B77) — metric labels and "% funded" copy
    /// on the property card.
    public static let textSoft400 = Color(hex: "827B77")
    /// Figma `text/soft-300` (#68748A) — transaction-row date text.
    public static let textSoft300 = Color(hex: "68748A")
    /// Figma `state/faded/dark` (#262626) — "+N" count pill text.
    public static let stateFadedDark = Color(hex: "262626")
    /// Figma `bg/surface-800` (#F7F7F7) — "+N" count pill background and
    /// property card distance-section background.
    public static let bgSurface800 = Color(hex: "F7F7F7")
    /// Figma `state/error/the-lightiest` (#FFEBEC) — outflow chip background.
    public static let stateErrorLightest = Color(hex: "FFEBEC")
    /// Outflow transaction icon-chip glyph (#D92D20).
    public static let stateErrorBase = Color(hex: "D92D20")
    /// Investment transaction icon-chip glyph (#1D4ED8).
    public static let stateInformationBase = Color(hex: "1D4ED8")
    /// Peach gradient stop for the "Earn Rewards" banner (#FFDBCB).
    public static let bannerPeach = Color(hex: "FFDBCB")
    /// Figma `success/light` (#D0DABC) — funding progress track on the
    /// property card.
    public static let successLight = Color(hex: "D0DABC")

    /// Fill colour for the rewards lock-disclaimer surface (#F9FAFC).
    public static let lockDisclaimerBackground = Color(hex: "F9FAFC")

    /// 1pt border colour for the rewards lock-disclaimer surface (#F4F5F6).
    public static let lockDisclaimerStroke = Color(hex: "F4F5F6")

    /// Figma `CoolGray/20` (#DDE1E6) — property-thumbnail placeholder fill and
    /// the spec-separator ("|") on property summary rows.
    public static let coolGray20 = Color(hex: "DDE1E6")
}
