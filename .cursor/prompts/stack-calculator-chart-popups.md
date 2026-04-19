# Stack Calculator and Chart Popups

## Context

Modify the calculator and chart popup presentation behavior so that when users click "View Chart" in the InvestmentCalculatorView:
1. The calculator popup should remain open (not dismissed)
2. The chart popup should appear above/on top of the calculator popup
3. When the chart is closed, it should return to the calculator popup (which remains visible), not to the property details view

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where calculator and chart popups are presented
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorView.swift` - Calculator view with "View Chart" button
- `DesignSystem/Sources/DesignSystem/Extensions/View+BluredPopup.swift` - Popup extension that handles presentation

## Instructions

### Step 1: Remove Calculator Dismissal from onViewChart Action
**Action:** Update the `onViewChart` callback in PropertyDetailView to not dismiss the calculator popup when opening the chart.

**Objective:** Keep the calculator popup visible when the chart is opened, allowing both popups to be visible simultaneously with the chart on top.

**Rationale:** Currently, the `onViewChart` action sets `showCalculator = false` before opening the chart. This causes the calculator to close. Instead, we should only set `showCalculatorChart = true` without dismissing the calculator, allowing both popups to be visible at the same time.

**Example:**
```swift
// Current implementation (around line 225):
onViewChart: {
    showCalculator = false  // Remove this line
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        showCalculatorChart = true
    }
}

// Updated implementation:
onViewChart: {
    // Simply open the chart without closing calculator
    showCalculatorChart = true
}
```

**Note:** Remove the `DispatchQueue.main.asyncAfter` delay since we're no longer waiting for the calculator to dismiss. The chart can open immediately.

### Step 2: Update Chart Dismissal to Keep Calculator Open
**Action:** Ensure that when the chart popup is dismissed, it doesn't affect the calculator popup state, allowing the calculator to remain visible.

**Objective:** When users close the chart (via close button or tap outside), they should return to the calculator popup, not the property details view.

**Rationale:** The chart's `onDismiss` callback currently sets `showCalculatorChart = false`, which is correct. However, we need to ensure that `showCalculator` remains `true` so the calculator stays visible. Since we're no longer dismissing the calculator when opening the chart, this should work automatically, but we should verify the state management.

**Example:**
```swift
// In PropertyDetailView, the chart popup's onDismiss callback (around line 256):
.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: nil  // This is fine - the binding will handle state
) {
    InvestmentCalculatorChartView(
        // ... parameters ...
        onDismiss: {
            showCalculatorChart = false
            // Don't modify showCalculator - it should remain true
        }
    )
}
```

**Verification:** Ensure that `showCalculator` state is not modified when the chart is dismissed. The calculator should remain visible.

### Step 3: Verify Popup Stacking Behavior
**Action:** Test and verify that both popups can be visible simultaneously with proper z-ordering.

**Objective:** Ensure the chart popup appears above the calculator popup visually, with the calculator's blurred background still visible behind the chart.

**Rationale:** SwiftUI's `.popup()` modifier creates overlays. When multiple popups are active, they should stack properly. The chart popup (added later in the view hierarchy) should appear on top of the calculator popup. Both should have their blurred backgrounds, creating a layered effect.

**Example:**
```swift
// The order of popup modifiers matters - chart should be added after calculator
.popup(isPresented: $showCalculator, ...) {
    // Calculator content
}
.popup(isPresented: $showCalculatorChart, ...) {
    // Chart content - this will appear on top
}
```

**Note:** The popup implementation in `View+BluredPopup.swift` uses overlays, so multiple popups will stack correctly. The chart popup (declared second) will render on top of the calculator popup.

### Step 4: Adjust Chart Popup Styling for Layered Presentation
**Action:** Consider adjusting the chart popup's visual styling to work better when displayed above the calculator.

**Objective:** Ensure the chart popup is visually distinct and clearly appears above the calculator when both are visible.

**Rationale:** When both popups are visible, the chart should be clearly the active/focused popup. We may want to ensure proper spacing, sizing, or visual hierarchy to make it clear that the chart is on top.

**Example:**
```swift
// The chart popup already has its own white background and shadow
// This should be sufficient to distinguish it from the calculator below
// If needed, we can add additional visual separation:

.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: nil
) {
    InvestmentCalculatorChartView(
        // ... parameters ...
    )
    .padding(.horizontal, 16)
    .scaleEffect(showCalculatorChart ? 1.0 : 0.95)  // Optional: slight scale to emphasize it's on top
    .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)  // Optional: stronger shadow
}
```

**Note:** The existing styling should be sufficient, but these are optional enhancements if needed for better visual hierarchy.

### Step 5: Handle Tap Outside Behavior
**Action:** Ensure that tapping outside the chart popup only dismisses the chart, not the calculator.

**Objective:** When users tap outside the chart popup, only the chart should close, leaving the calculator visible.

**Rationale:** The `dismissOnTapOutside: true` parameter in the chart popup should only affect the chart's visibility. Since the calculator popup is a separate popup with its own `dismissOnTapOutside` setting, tapping outside the chart should only close the chart, not the calculator.

**Example:**
```swift
// Calculator popup - allow tap outside to dismiss calculator
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,  // Can dismiss calculator
    onDismiss: nil
) {
    // Calculator content
}

// Chart popup - allow tap outside to dismiss only chart
.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true,  // Only dismisses chart
    onDismiss: nil
) {
    // Chart content
}
```

**Note:** When the chart is visible, tapping outside it will only set `showCalculatorChart = false`. The calculator popup remains active because `showCalculator` is still `true`. The popup implementation handles this correctly since each popup manages its own state independently.

### Step 6: Update Calculator Close Button Behavior
**Action:** Ensure the calculator's close button behavior is correct when the chart is also open.

**Objective:** When both popups are visible, closing the calculator should also close the chart (since chart depends on calculator), but closing the chart should keep the calculator open.

**Rationale:** The calculator is the parent context for the chart. If the user closes the calculator while the chart is open, it makes sense to close both. However, closing the chart should only close the chart, returning to the calculator.

**Example:**
```swift
// In PropertyDetailView, calculator popup's onDismiss:
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: {
        // If calculator is dismissed, also dismiss chart if it's open
        if showCalculatorChart {
            showCalculatorChart = false
        }
    }
) {
    InvestmentCalculatorView(
        // ... parameters ...
        onDismiss: {
            showCalculator = false
            // Chart will be dismissed in onDismiss callback above
        }
    )
}
```

**Alternative Approach:** We can handle this in the calculator's `onDismiss` callback:
```swift
onDismiss: {
    showCalculator = false
    // Also close chart if it's open
    showCalculatorChart = false
}
```

## Final Notes

- The calculator popup should remain open when "View Chart" is clicked
- The chart popup should appear above the calculator popup
- Both popups can be visible simultaneously
- Closing the chart should return to the calculator (not property details)
- Closing the calculator should also close the chart (if open)
- The popup stacking order is determined by the order of `.popup()` modifiers in the view
- Each popup manages its own state independently
- Tap outside behavior should only affect the topmost popup (chart)
- Remove the delay when opening chart since calculator no longer needs to dismiss first
- Verify that the visual hierarchy is clear when both popups are visible

