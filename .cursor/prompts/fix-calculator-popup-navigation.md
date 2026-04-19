# Fix Calculator Popup Navigation and Chart Presentation

## Context

Fix two issues with the investment calculator popup implementation:
1. The chart view (`InvestmentCalculatorChartView`) currently uses `.sheet()` presentation - it should use the blurred popup from DesignSystem for consistency
2. The close button in the blurred popup (via `View+BluredPopup.swift`) is incorrectly dismissing the entire PropertyDetailView and navigating back to the main screen, instead of just closing the popup and returning to the property detail view

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where calculator and chart are presented
- `DesignSystem/Sources/DesignSystem/Extensions/View+BluredPopup.swift` - Popup extension that handles presentation and dismissal
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorChartView.swift` - Chart view component that needs popup presentation
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorView.swift` - Calculator view that uses popup

## Instructions

### Step 1: Replace Chart Sheet with Blurred Popup
**Action:** Replace the `.sheet()` modifier for the calculator chart with the `.popup()` modifier from `View+BluredPopup.swift`.

**Objective:** Use the DesignSystem's blurred popup presentation for the chart view, matching the calculator popup presentation style for visual consistency.

**Rationale:** The calculator already uses `.popup()` for presentation. The chart should use the same presentation method to maintain visual consistency throughout the investment calculator flow. Both calculator and chart should have the same blurred background overlay and animation behavior.

**Example:**
```swift
// Remove the existing .sheet(isPresented: $showCalculatorChart) modifier (around line 229)
// Replace with:
.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: nil
) {
    InvestmentCalculatorChartView(
        titleText: "Investment Calculator",
        projectedReturnTitleText: "Projected Total Return of",
        projectedReturnText: formattedProjectedReturn,
        projectedReturnSuffixText: " in 5 years",
        closeButtonText: "Close Chart",
        xAxisTitle: "Year",
        yAxisTitle: "Amount",
        yAxisValueFormatter: { value in
            let thousands = Int(value / 1000)
            return "$\(thousands)K"
        },
        investments: chartData
    )
    .padding(.horizontal, 16)
}
```

**Note:** The `InvestmentCalculatorChartView` already has its own white background and styling, so it will display correctly within the popup. The popup will handle the blurred background and overlay automatically.

### Step 2: Fix Popup Close Button Navigation Issue
**Action:** Investigate and fix the close button behavior in `InvestmentCalculatorView` and `InvestmentCalculatorChartView` to ensure they only dismiss the popup, not the entire PropertyDetailView.

**Objective:** When users tap the close button (X icon) in either the calculator or chart popup, it should only dismiss the popup and return to the PropertyDetailView, not navigate back to the main screen.

**Rationale:** The popup's close button is likely using `@Environment(\.dismiss)` which dismisses the entire view hierarchy instead of just the popup. We need to ensure the close action only sets the popup's presentation state to `false` without triggering navigation dismissal.

**Example - Check InvestmentCalculatorView:**
```swift
// In InvestmentCalculatorView.swift, verify the close button implementation
// It should use the dismiss environment value, but this should only dismiss the popup
// If it's dismissing the PropertyDetailView, we need to pass a custom dismiss action

// Current implementation likely has:
@Environment(\.dismiss) private var dismiss

// In the close button:
Button { dismiss() } label: {
    Image(systemName: "xmark.circle.fill")
        .font(.title2)
        .foregroundColor(.gray)
}

// This should work correctly if the popup is presented correctly
// If it doesn't, we may need to pass a custom onDismiss callback
```

**Example - Update PropertyDetailView popup calls:**
```swift
// Update calculator popup to handle dismiss correctly
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: {
        // Ensure we're only dismissing the popup, not navigating away
        // This callback is called when popup is dismissed
        // Should be empty or handle any cleanup needed
    }
) {
    InvestmentCalculatorView(
        // ... existing parameters ...
    )
    .padding(.horizontal, 24)
}

// Update chart popup similarly
.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: {
        // Ensure we're only dismissing the popup
    }
) {
    InvestmentCalculatorChartView(
        // ... existing parameters ...
    )
    .padding(.horizontal, 16)
}
```

### Step 3: Verify Popup Dismissal Behavior
**Action:** Ensure that the `View+BluredPopup.swift` implementation correctly handles dismissal without affecting parent view navigation.

**Objective:** Verify that when a popup is dismissed (via close button or tap outside), it only affects the popup's presentation state and doesn't trigger any parent view dismissal.

**Rationale:** The `View+BluredPopup.swift` uses a modifier pattern. We need to ensure that the `@Environment(\.dismiss)` used within the popup content (InvestmentCalculatorView and InvestmentCalculatorChartView) only dismisses the popup context, not the entire navigation stack.

**Example - Check View+BluredPopup.swift:**
```swift
// Review the popup implementation to ensure dismiss() within popup content
// only affects the popup, not parent views

// The popup modifier should create an isolated presentation context
// If InvestmentCalculatorView uses @Environment(\.dismiss), it should
// dismiss only within the popup's context

// If the issue persists, we may need to:
// 1. Pass explicit dismiss callbacks instead of using @Environment(\.dismiss)
// 2. Or ensure the popup creates a proper presentation context
```

**Alternative Solution - Use Explicit Dismiss Callbacks:**
If `@Environment(\.dismiss)` continues to cause issues, we can pass explicit dismiss actions:

```swift
// In InvestmentCalculatorView, add an optional onDismiss parameter
public struct InvestmentCalculatorView: View {
    // ... existing properties ...
    let onDismiss: (() -> Void)?
    
    public init(
        // ... existing parameters ...
        onDismiss: (() -> Void)? = nil
    ) {
        // ... existing initialization ...
        self.onDismiss = onDismiss
    }
    
    // In the close button:
    Button {
        onDismiss?() ?? dismiss()
    } label: {
        Image(systemName: "xmark.circle.fill")
            .font(.title2)
            .foregroundColor(.gray)
    }
}

// Then in PropertyDetailView:
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: nil
) {
    InvestmentCalculatorView(
        // ... existing parameters ...
        onDismiss: {
            showCalculator = false
        }
    )
    .padding(.horizontal, 24)
}
```

### Step 4: Test Navigation Flow
**Action:** Verify the complete navigation flow after implementing the fixes.

**Objective:** Ensure that:
1. Opening calculator popup from PropertyDetailView works correctly
2. Closing calculator popup returns to PropertyDetailView (not main screen)
3. Opening chart popup from calculator works correctly
4. Closing chart popup returns to calculator (if opened from calculator) or PropertyDetailView (if opened directly)
5. Tapping outside popup dismisses it correctly
6. PropertyDetailView remains visible and accessible after popup dismissal

**Rationale:** Comprehensive testing ensures the navigation hierarchy is preserved and users can navigate through the calculator flow without unexpected navigation behavior.

**Test Cases:**
1. Tap calculator button → Calculator popup appears → Tap X → Returns to PropertyDetailView
2. Tap calculator button → Calculator popup appears → Tap "View Chart" → Chart popup appears → Tap "Close Chart" → Returns to PropertyDetailView (calculator was dismissed)
3. Tap calculator button → Calculator popup appears → Tap outside popup → Popup dismisses → Returns to PropertyDetailView
4. Navigate to PropertyDetailView from main screen → Open calculator → Close calculator → Should still be on PropertyDetailView, not main screen

## Final Notes

- Both calculator and chart should use `.popup()` for consistent presentation
- The close button should only dismiss the popup, not the entire PropertyDetailView
- If `@Environment(\.dismiss)` causes navigation issues, use explicit dismiss callbacks
- Verify that the popup's dismiss behavior doesn't interfere with the navigation stack
- Ensure PropertyDetailView remains the active view after popup dismissal
- Test all navigation paths to ensure correct behavior
- The popup should create an isolated presentation context that doesn't affect parent navigation

