# Fix Chart Initialization Bug

## Context

There is a bug where opening the chart view from the InvestmentCalculatorView displays an empty chart with "0 AED" for the projected return. However, when users change any value in the calculator fields, the chart updates and shows the correct amounts. This indicates that the calculation isn't being triggered before the chart opens, or the chart data isn't initialized properly.

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where calculator and chart are managed
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorView.swift` - Calculator view component
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorChartView.swift` - Chart view component

## Instructions

### Step 1: Ensure Calculation Runs Before Opening Chart
**Action:** Ensure `calculateInvestmentReturns()` is called before setting `showCalculatorChart = true` in the `onViewChart` action.

**Objective:** Guarantee that chart data (`chartData`) and projected return (`projectedTotalReturn`) are calculated and up-to-date before the chart popup is displayed.

**Rationale:** The chart displays data from `chartData` and `projectedTotalReturn` state variables. If these aren't calculated before the chart opens, it will show empty/zero values. The calculation should run immediately before opening the chart to ensure fresh data.

**Example:**
```swift
// Current implementation (around line 226):
onViewChart: {
    showCalculatorChart = true
}

// Fixed implementation:
onViewChart: {
    // Ensure calculation is up-to-date before opening chart
    calculateInvestmentReturns()
    showCalculatorChart = true
}
```

**Note:** This ensures that any recent changes to calculator values are reflected in the chart data before the chart is displayed.

### Step 2: Initialize Calculation When Calculator Opens
**Action:** Ensure `calculateInvestmentReturns()` is called when the calculator popup first opens, not just when values change.

**Objective:** Initialize chart data and projected return values when the calculator is first displayed, so the chart has valid data even if no values have been changed yet.

**Rationale:** When the calculator first opens, the initial values (from state variables or property data) should be calculated immediately. This ensures the chart always has valid data to display, even on first open.

**Example:**
```swift
// In PropertyDetailView, when calculator button is clicked (around line 385):
Button(action: {
    calculateInvestmentReturns()  // This should already be here
    showCalculator = true
})

// Verify this is called, and also ensure calculation runs when calculator opens:
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: { ... }
) {
    InvestmentCalculatorView(
        // ... parameters ...
    )
    .padding(.horizontal, 24)
    .onAppear {
        // Ensure calculation runs when calculator view appears
        calculateInvestmentReturns()
    }
}
```

**Alternative Approach:** Call calculation in the popup's `onDismiss` callback or use a different lifecycle hook if `onAppear` doesn't work within the popup content.

### Step 3: Verify Initial State Values Are Set
**Action:** Check that `initialInvestment`, `annualPropertyValueGrowth`, and `netRentalReturn` have valid default values or are initialized from property data before the calculator opens.

**Objective:** Ensure calculator state variables have meaningful values (not zero or uninitialized) before calculations run.

**Rationale:** If state variables are zero or uninitialized, the calculation will produce zero results. We need to ensure these values are set either from defaults or property data before the calculator opens.

**Example:**
```swift
// Verify initialization in onAppear (around line 246):
.onAppear {
    // ... existing onAppear code ...
    
    // Initialize calculator when property loads
    if viewModel.property != nil {
        initializeCalculatorFromProperty()
    }
    
    // Also ensure calculation runs even if property hasn't loaded yet
    // This handles the case where calculator is opened before property loads
    if chartData.isEmpty || projectedTotalReturn == 0 {
        calculateInvestmentReturns()
    }
}
```

**Check:** Verify that `initializeCalculatorFromProperty()` is being called and that it sets valid values before calling `calculateInvestmentReturns()`.

### Step 4: Add Calculation Trigger on Calculator View Appear
**Action:** Add an `onAppear` modifier to the InvestmentCalculatorView content within the popup to trigger calculation when the calculator view appears.

**Objective:** Ensure calculation runs when the calculator popup is displayed, even if it's the first time opening it.

**Rationale:** The calculator view might appear before property data is fully loaded, or the initial calculation might not have run. Adding `onAppear` ensures calculation happens when the calculator view becomes visible.

**Example:**
```swift
.popup(
    isPresented: $showCalculator,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: { ... }
) {
    InvestmentCalculatorView(
        // ... all parameters ...
    )
    .padding(.horizontal, 24)
    .onAppear {
        // Trigger calculation when calculator view appears
        // This ensures chart data is ready even on first open
        calculateInvestmentReturns()
    }
}
```

**Note:** This provides a safety net to ensure calculation runs when the calculator view is displayed, regardless of when it was triggered.

### Step 5: Verify Chart Data Binding
**Action:** Verify that the chart view is receiving the correct data from `chartData` and `projectedTotalReturn` state variables.

**Objective:** Ensure the chart view is properly bound to the state variables and updates when they change.

**Rationale:** The chart should display data from `chartData` array and `projectedTotalReturn`. If these aren't properly bound or are empty when the chart opens, it will show empty/zero values.

**Example:**
```swift
// Verify chart popup receives correct data (around line 244):
.popup(
    isPresented: $showCalculatorChart,
    blurIntensity: .standard,
    dismissOnTapOutside: true,
    onDismiss: nil
) {
    InvestmentCalculatorChartView(
        titleText: "Investment Calculator",
        projectedReturnTitleText: "Projected Total Return of",
        projectedReturnText: formattedProjectedReturn,  // Should use current projectedTotalReturn
        projectedReturnSuffixText: " in 5 years",
        closeButtonText: "Close Chart",
        xAxisTitle: "Year",
        yAxisTitle: "Amount",
        yAxisValueFormatter: { value in
            let thousands = Int(value / 1000)
            return "$\(thousands)K"
        },
        investments: chartData,  // Should contain 5 InvestmentData items
        onDismiss: {
            showCalculatorChart = false
        }
    )
    .padding(.horizontal, 16)
}
```

**Check:** Verify that `formattedProjectedReturn` computed property uses `projectedTotalReturn` and that `chartData` contains 5 items before the chart opens.

### Step 6: Add Debug Logging (Optional but Recommended)
**Action:** Add temporary logging to verify calculation is running and data is populated before chart opens.

**Objective:** Debug and verify that calculations are running at the right times and producing correct data.

**Rationale:** Adding logging helps identify exactly when calculations run and what values are produced, making it easier to diagnose the issue.

**Example:**
```swift
private func calculateInvestmentReturns() {
    let fixedYears = 5
    let annualRental = initialInvestment * (netRentalReturn / 100.0)
    let growthMultiplier = 1.0 + (annualPropertyValueGrowth / 100.0)
    
    var totalReturn = initialInvestment
    var chartItems: [InvestmentData] = []
    let currentYear = Calendar.current.component(.year, from: Date())
    
    for i in 0..<fixedYears {
        let year = currentYear + i
        let rentalIncome = annualRental * Double(i + 1)
        let appreciation = initialInvestment * pow(growthMultiplier, Double(i + 1)) - initialInvestment
        let value = initialInvestment + rentalIncome + appreciation
        
        totalReturn = value
        
        chartItems.append(
            InvestmentData(
                year: year,
                invested: initialInvestment,
                projected: value
            ))
    }
    
    projectedTotalReturn = totalReturn
    chartData = chartItems
    
    // Debug logging (remove after fixing)
    print("📊 Calculation complete:")
    print("   Initial Investment: \(initialInvestment)")
    print("   Projected Total Return: \(projectedTotalReturn)")
    print("   Chart Data Count: \(chartData.count)")
    print("   Chart Data: \(chartData.map { "\($0.year): \($0.projected)" })")
}
```

**Note:** Remove debug logging after confirming the fix works.

## Final Notes

- The calculation must run before opening the chart to ensure data is ready
- Initial values should be set (from defaults or property data) before calculations
- Calculation should trigger when calculator opens, not just when values change
- Chart data (`chartData`) should contain exactly 5 items before chart opens
- Projected return (`projectedTotalReturn`) should be calculated before chart opens
- Verify that `formattedProjectedReturn` uses the current `projectedTotalReturn` value
- Consider adding `onAppear` to calculator view to ensure calculation runs on display
- The bug likely occurs because calculation isn't triggered before chart opens, or initial values are zero/uninitialized
- When values change in calculator, calculation runs and chart updates correctly - this confirms the calculation logic works, but initialization is the issue

