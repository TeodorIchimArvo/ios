# Fix Calculator Overlay Issues

## Context

Fix three issues with the investment calculator overlay implementation in PropertyDetailView:
1. The calculator overlay is floating too far from the tab bar - it should stick directly to the tab bar
2. The calculator button currently uses `.sheet()` presentation - it should use the blurred popup from DesignSystem instead
3. The Dirham currency icon is duplicated - CurrencyText component already includes the currency symbol, so the manual dirhamSign icon should be removed

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where calculator overlay is implemented
- `DesignSystem/Sources/DesignSystem/Extensions/View+BluredPopup.swift` - Popup extension to use for calculator presentation
- `DesignSystem/Sources/DesignSystem/Components/CurrencyText/CurrencyText.swift` - CurrencyText component that already includes currency symbol

## Instructions

### Step 1: Fix Calculator Overlay Positioning
**Action:** Adjust the bottom padding of the calculator overlay to position it directly above the tab bar instead of floating far above it.

**Objective:** Make the calculator overlay stick to the bottom of the screen, positioned just above the tab bar, matching the design shown in the screenshot.

**Rationale:** Currently the overlay has `.padding(.bottom, 100)` which creates too much space. The overlay should be positioned at the bottom of the safe area, accounting for the tab bar height. The `ScrollableBottomSheet` already includes tab bar height in its calculations via `includeTabBarHeight: true`, so the overlay should align with the bottom of the scrollable content area.

**Example:**
```swift
// Update the overlay positioning (around line 155-159)
.overlay(alignment: .bottom) {
    calculatorOverlayButton
        .padding(.horizontal, 16)
        .padding(.bottom, 0)  // Remove or significantly reduce bottom padding
        .safeAreaInset(edge: .bottom) {
            // Ensure it respects tab bar space
            Color.clear.frame(height: 0)
        }
}
```

**Alternative approach:** If the overlay needs to be positioned relative to the tab bar, consider using `.safeAreaInset(edge: .bottom)` or adjusting the padding to account for the actual tab bar height (typically 49-83 points depending on device).

### Step 2: Replace Sheet with Blurred Popup
**Action:** Replace the `.sheet()` modifier for the calculator with the `.popup()` modifier from `View+BluredPopup.swift`.

**Objective:** Use the DesignSystem's blurred popup presentation instead of a standard sheet, providing a more integrated visual experience with background blur.

**Rationale:** The `View+BluredPopup.swift` extension provides a `.popup()` modifier that creates a blurred background overlay with the popup content centered. This matches the design pattern used elsewhere in the app (like the map popup) and provides better visual integration than a standard sheet.

**Example:**
```swift
// Remove the existing .sheet(isPresented: $showCalculator) modifier (around line 177)
// Replace with:
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: nil
) {
    InvestmentCalculatorView(
        titleText: "Investment Calculator",
        initialInvestmentTitleText: "Initial Investment",
        propertyGrowthTitleText: "Annual Property Value Growth,",
        expectedAnnualYieldTitleText: "Net Rental Return",
        projectedReturnTitleText: "Projected Total Return of",
        projectedReturnText: formattedProjectedReturn,
        projectedReturnSuffixText: " in 5 years",
        viewChartButtonText: "View Chart",
        initialInvestmentValueText: formattedInitialInvestment,
        propertyGrowthValueText: formattedGrowth,
        expectedAnnualYieldValueText: formattedRentalReturn,
        onDecrementInitialInvestment: {
            if initialInvestment > 0 {
                initialInvestment = max(0, initialInvestment - 100)
                calculateInvestmentReturns()
            }
        },
        onIncrementInitialInvestment: {
            initialInvestment += 100
            calculateInvestmentReturns()
        },
        onDecrementGrowth: {
            if annualPropertyValueGrowth > 0 {
                annualPropertyValueGrowth = max(0, annualPropertyValueGrowth - 1)
                calculateInvestmentReturns()
            }
        },
        onIncrementGrowth: {
            annualPropertyValueGrowth += 1
            calculateInvestmentReturns()
        },
        onDecrementAnnualYield: {
            if netRentalReturn > 0 {
                netRentalReturn = max(0, netRentalReturn - 0.1)
                calculateInvestmentReturns()
            }
        },
        onIncrementAnnualYield: {
            netRentalReturn += 0.1
            calculateInvestmentReturns()
        },
        onViewChart: {
            showCalculator = false  // Dismiss calculator first
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showCalculatorChart = true  // Show chart after animation
            }
        }
    )
    .padding(.horizontal, 24)
}
```

**Note:** The InvestmentCalculatorView already has its own white background and styling, so it will display correctly within the popup. The popup will handle the blurred background and overlay automatically.

### Step 3: Remove Duplicate Dirham Icon
**Action:** Remove the manual `Image.dirhamSign` from the calculator overlay button's price display, since `CurrencyText` already includes the currency symbol.

**Objective:** Eliminate the duplicate currency symbol display, showing only the currency symbol provided by CurrencyText component.

**Rationale:** The `CurrencyText.semiBold()` component automatically formats currency values with the appropriate currency symbol (AED/Dirham) based on the currency code. Adding a separate `Image.dirhamSign` creates a duplicate symbol. The CurrencyText component should handle all currency formatting and symbol display.

**Example:**
```swift
// Update the price input field in calculatorOverlayButton (around line 383-394)
// Remove the HStack with dirhamSign and just use CurrencyText directly:

// BEFORE:
// Price input field
HStack(spacing: 4) {
    Image.dirhamSign
        .resizable()
        .aspectRatio(contentMode: .fit)
        .frame(width: 16, height: 16)
        .foregroundStyle(Color.darkGray)
    
    CurrencyText.semiBold(
        value: initialInvestment,
        size: 16,
        color: .darkGray
    )
}
.frame(maxWidth: .infinity)
.padding(.horizontal, 12)
.padding(.vertical, 12)
.background(Color.white)
.cornerRadius(8)
.overlay(
    RoundedRectangle(cornerRadius: 8)
        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
)

// AFTER:
// Price input field
CurrencyText.semiBold(
    value: initialInvestment,
    size: 16,
    color: .darkGray
)
.frame(maxWidth: .infinity)
.padding(.horizontal, 12)
.padding(.vertical, 12)
.background(Color.white)
.cornerRadius(8)
.overlay(
    RoundedRectangle(cornerRadius: 8)
        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
)
```

### Step 4: Update Chart Presentation (Optional but Recommended)
**Action:** Consider updating the chart presentation to also use the blurred popup for consistency, or keep it as a sheet if the design requires it.

**Objective:** Maintain visual consistency in popup presentations throughout the app.

**Rationale:** If the calculator uses a blurred popup, the chart could also use the same presentation style for consistency. However, if the design specifically requires the chart to be a sheet (for example, if it needs to be draggable or have specific sheet behaviors), keep it as `.sheet()`.

**Example:**
```swift
// Option 1: Keep chart as sheet (if design requires sheet behavior)
.sheet(isPresented: $showCalculatorChart) {
    // ... existing chart sheet code ...
}

// Option 2: Convert chart to popup for consistency
.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true
) {
    InvestmentCalculatorChartView(
        // ... existing chart parameters ...
    )
    .padding(.horizontal, 16)
}
```

## Final Notes

- The calculator overlay should be positioned at the bottom of the scrollable content area, directly above the tab bar
- Use `.popup()` from `View+BluredPopup.swift` instead of `.sheet()` for the calculator presentation
- Remove the duplicate `Image.dirhamSign` since `CurrencyText` already includes the currency symbol
- Ensure the popup dismisses correctly when tapping outside or using the close button
- The blurred popup will automatically handle background blur and overlay animations
- Test that the calculator overlay remains visible and accessible while scrolling through property details
- Verify that the currency formatting displays correctly without the duplicate symbol

