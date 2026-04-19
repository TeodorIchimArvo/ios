# Investment Calculator Overlay Implementation

## Context

Implement a fixed investment calculator overlay button on the PropertyDetailView that displays an investment calculator modal when tapped. The calculator should allow users to adjust investment parameters and view projected returns via a chart visualization. The calculator icon asset exists in the DesignSystem but needs to be exposed in the Image extension. The InvestmentCalculatorView and InvestmentCalculatorChartView components are already implemented in the DesignSystem module and ready to use.

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where overlay should be added
- `DesignSystem/Sources/DesignSystem/Extensions/Image+DesignSystem.swift` - Where calculator icon should be exposed
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorView.swift` - Calculator view component (already implemented)
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorChartView.swift` - Chart view component (already implemented)

## Instructions

### Step 1: Expose Calculator Icon in DesignSystem
**Action:** Add a static property for the calculator icon in `DesignSystem/Sources/DesignSystem/Extensions/Image+DesignSystem.swift`.

**Objective:** Make the calculator icon accessible throughout the app using `Image.calculator` syntax, consistent with other design system icons.

**Rationale:** The calculator icon asset exists at `DesignSystem/Sources/DesignSystem/Assets.xcassets/Icons/calculator.imageset/` but is not exposed in the Image extension. Following the existing pattern (e.g., `Image.chartIcon`, `Image.sparkles`), we need to add a static property.

**Example:**
```swift
// Add after line 182 (after noticeCircled)
/// calculator icon
static let calculator = Image("calculator", bundle: Bundle.module)
```

### Step 2: Add State Variables for Calculator Presentation
**Action:** Add `@State` variables in `PropertyDetailView` to control the presentation of calculator views.

**Objective:** Manage the presentation state for both the calculator modal and chart view independently.

**Rationale:** PropertyDetailView already uses `.sheet()` for share functionality (line 155) and `.popup()` for map (line 160). We need separate state variables to control calculator and chart presentations independently, allowing the chart to be presented from within the calculator view.

**Example:**
```swift
// Add after line 67 (after isDocumentsExpanded)
@State private var showCalculator: Bool = false
@State private var showCalculatorChart: Bool = false
```

### Step 3: Add Calculator State Management Variables
**Action:** Add `@State` variables to store calculator input values and calculated results in `PropertyDetailView`.

**Objective:** Maintain calculator state (initial investment, growth percentage, rental return) and computed projected returns.

**Rationale:** The calculator needs to track user inputs and perform calculations based on the provided formulas. These values should persist while the calculator is open and update the projected return display in real-time.

**Example:**
```swift
// Add after showCalculatorChart state
@State private var initialInvestment: Double = 2000
@State private var annualPropertyValueGrowth: Double = 10.0  // percentage
@State private var netRentalReturn: Double = 5.0  // percentage
@State private var projectedTotalReturn: Double = 0.0
@State private var chartData: [InvestmentData] = []
```

### Step 4: Implement Investment Calculation Logic
**Action:** Create a function that calculates projected returns and chart data based on the provided formulas.

**Objective:** Compute annual rental income, appreciation, and total value for each of the 5 years, generating data for both the projected return text and chart visualization.

**Rationale:** The calculation logic follows specific formulas:
- `annualRental = initialInvestment * (netRentalReturn / 100)`
- `annualAppreciation = initialInvestment * (1 + annualPropertyValueGrowth / 100)`
- `totalAppreciation = initialInvestment * (1 + annualPropertyValueGrowth / 100)^5`
- For each year i (0-4): `rentalIncome = annualRental * (i + 1)`, `appreciation = annualAppreciation * (i + 1)`, `value = initialInvestment + rentalIncome + appreciation`

**Example:**
```swift
// Add in MARK: - Helpers section (around line 922)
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
        
        chartItems.append(InvestmentData(
            year: year,
            invested: initialInvestment,
            projected: value
        ))
    }
    
    projectedTotalReturn = totalReturn
    chartData = chartItems
}
```

### Step 5: Create Calculator Input Row Component
**Action:** Create a helper function or computed property that formats calculator input values for display in InvestmentCalculatorView.

**Objective:** Format currency and percentage values according to the app's display standards, matching the format used in InvestmentCalculatorView preview.

**Rationale:** InvestmentCalculatorView expects formatted strings for display (e.g., "AED 2,000", "10 %", "5.3 %"). We need to format the state variables consistently.

**Example:**
```swift
// Add in MARK: - Helpers section
private var formattedInitialInvestment: String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = "AED"
    formatter.maximumFractionDigits = 0
    return formatter.string(from: NSNumber(value: initialInvestment)) ?? "AED \(Int(initialInvestment))"
}

private var formattedGrowth: String {
    return "\(Int(annualPropertyValueGrowth)) %"
}

private var formattedRentalReturn: String {
    return String(format: "%.1f %%", netRentalReturn)
}

private var formattedProjectedReturn: String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = "AED"
    formatter.maximumFractionDigits = 0
    return formatter.string(from: NSNumber(value: projectedTotalReturn)) ?? "AED \(Int(projectedTotalReturn))"
}
```

### Step 6: Add Fixed Calculator Overlay Button
**Action:** Add a fixed-position calculator button overlay to the PropertyDetailView body, positioned to match the first screenshot (bottom area, likely above bottom buttons).

**Objective:** Display a persistent calculator button that remains visible as users scroll through property details, matching the design shown in the first screenshot.

**Rationale:** The screenshot shows a white card with rounded corners containing a calculator icon button, price input field, and add button. The calculator button should be fixed in position and always visible.

**Example:**
```swift
// Add in body's ZStack, after the ScrollableBottomSheet (around line 145)
.overlay(alignment: .bottom) {
    calculatorOverlayButton
        .padding(.horizontal, 16)
        .padding(.bottom, 100)  // Adjust based on bottom button spacing
}
```

### Step 7: Implement Calculator Overlay Button View
**Action:** Create a computed property `calculatorOverlayButton` that renders the calculator button card matching the first screenshot design.

**Objective:** Display a white card with rounded corners containing the calculator icon button, matching the visual design from the screenshot.

**Rationale:** The screenshot shows a specific card design with calculator icon. This should be implemented as a separate view component for maintainability, using the calculator icon from DesignSystem.

**Example:**
```swift
// Add in MARK: - Components section (after topNavigationBar, around line 269)
private var calculatorOverlayButton: some View {
    HStack(spacing: 12) {
        // Calculator button
        Button(action: {
            calculateInvestmentReturns()  // Calculate initial values
            showCalculator = true
        }) {
            Image.calculator
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 44, height: 44)
                .foregroundStyle(Color.darkGray)
                .frame(width: 44, height: 44)
                .background(Color(.sand7) ?? Color.gray.opacity(0.2))
                .cornerRadius(8)
        }
        
        // Price input field (if needed based on design)
        // Add price display or input field here if shown in screenshot
        
        Spacer()
        
        // Add button (if shown in screenshot)
        // Implement add button if present in design
    }
    .padding(16)
    .background(Color.white)
    .cornerRadius(12)
    .overlay(
        RoundedRectangle(cornerRadius: 12)
            .stroke(Color.darkGray.opacity(0.4), lineWidth: 1)
    )
    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
}
```

### Step 8: Add Calculator Sheet Presentation
**Action:** Add a `.sheet()` modifier to present InvestmentCalculatorView when `showCalculator` is true.

**Objective:** Display the InvestmentCalculatorView modal when the calculator button is tapped, matching the second screenshot design.

**Rationale:** PropertyDetailView already uses `.sheet()` for share functionality. We'll follow the same pattern, presenting InvestmentCalculatorView with all required parameters including the onViewChart action that sets `showCalculatorChart` to true.

**Example:**
```swift
// Add after the existing .sheet modifier (after line 159)
.sheet(isPresented: $showCalculator) {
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
    .presentationDetents([.medium, .large])
}
```

### Step 9: Add Calculator Chart Sheet Presentation
**Action:** Add a `.sheet()` modifier to present InvestmentCalculatorChartView when `showCalculatorChart` is true.

**Objective:** Display the InvestmentCalculatorChartView modal when "View Chart" is tapped in InvestmentCalculatorView, showing the bar chart visualization matching the third screenshot.

**Rationale:** The chart should be presented as a separate sheet, allowing users to view detailed annual projections. The chart data is already calculated in `chartData` from Step 4.

**Example:**
```swift
// Add after the calculator sheet modifier
.sheet(isPresented: $showCalculatorChart) {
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
    .presentationDetents([.medium, .large])
}
```

### Step 10: Initialize Calculator Values from Property Data
**Action:** Update the `calculateInvestmentReturns()` function to optionally initialize values from property data when available.

**Objective:** Pre-populate calculator with relevant property data (e.g., property price as initial investment, estimated yield as rental return) if available from `viewModel.property`.

**Rationale:** When a property is loaded, we should use its actual data as default calculator values to provide a more relevant starting point for users.

**Example:**
```swift
// Update calculateInvestmentReturns() to initialize from property if needed
private func initializeCalculatorFromProperty() {
    guard let property = viewModel.property else { return }
    
    // Use property price as initial investment if not already set
    if initialInvestment == 2000 {  // Only if still at default
        initialInvestment = property.price
    }
    
    // Use property's annual gross yield if available
    if netRentalReturn == 5.0 {  // Only if still at default
        netRentalReturn = property.annualGrossYield
    }
    
    calculateInvestmentReturns()
}

// Call this in onAppear after property loads (around line 174)
.onAppear {
    // ... existing onAppear code ...
    
    // Initialize calculator when property loads
    if viewModel.property != nil {
        initializeCalculatorFromProperty()
    }
}
```

### Step 11: Verify Calculator Icon Asset Exists
**Action:** Verify that the calculator icon asset file exists at the expected path and is properly configured.

**Objective:** Ensure the calculator icon can be loaded correctly when referenced in code.

**Rationale:** Before adding the icon reference, verify the asset exists and matches the naming convention used in other design system icons.

**Example:**
```swift
// Check that DesignSystem/Sources/DesignSystem/Assets.xcassets/Icons/calculator.imageset/Contents.json exists
// Verify the asset name matches "calculator" exactly
```

## Final Notes

- The calculator overlay button should remain fixed in position and visible while scrolling through property details
- All calculations should update in real-time as users adjust input values
- The chart should display data for exactly 5 years (fixedYears = 5)
- Currency formatting should use AED (UAE Dirham) consistently
- Percentage values should display with appropriate decimal precision (growth as integer, rental return with one decimal)
- Ensure proper state management so calculator and chart can be presented/dismissed independently
- Follow existing code patterns in PropertyDetailView for sheet presentations and state management
- The calculator icon should use the same styling pattern as other DesignSystem icons

