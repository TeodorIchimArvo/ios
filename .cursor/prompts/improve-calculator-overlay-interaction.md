# Improve Calculator Overlay Interaction

## Context

Enhance the calculator overlay button in PropertyDetailView to make it more interactive and functional:
1. The plus button should increment the initial investment value, matching the behavior of the increment buttons in the InvestmentCalculatorView
2. The price input field should be editable via keyboard, allowing users to manually enter or modify the investment amount
3. Changes made in the overlay should sync with the calculator state and trigger recalculation

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where calculator overlay is implemented
- `DesignSystem/Sources/DesignSystem/Components/InvestmentCalculatorView.swift` - Reference for increment/decrement behavior
- `DesignSystem/Sources/DesignSystem/Components/CurrencyText/CurrencyText.swift` - Currency display component (may need to be replaced with TextField)

## Instructions

### Step 1: Replace CurrencyText with Editable TextField
**Action:** Replace the `CurrencyText` component in the calculator overlay's price input field with a `TextField` that allows keyboard input and displays formatted currency.

**Objective:** Enable manual editing of the investment amount via keyboard input while maintaining proper currency formatting.

**Rationale:** `CurrencyText` is a display-only component. To allow manual editing, we need a `TextField` that can accept numeric input and format it as currency. The field should display the formatted value but allow users to tap and edit it directly.

**Example:**
```swift
// In calculatorOverlayButton, replace the CurrencyText with:
@FocusState private var isInvestmentFieldFocused: Bool

// In the price input field section:
TextField("", text: Binding(
    get: {
        // Display formatted value when not editing
        if isInvestmentFieldFocused {
            // Show raw number when editing
            return String(format: "%.0f", initialInvestment)
        } else {
            // Show formatted currency when not editing
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = "AED"
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: initialInvestment)) ?? ""
        }
    },
    set: { newValue in
        // Parse input and update initialInvestment
        let cleanedValue = newValue.replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "AED", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespaces)
        
        if let numericValue = Double(cleanedValue) {
            initialInvestment = max(0, numericValue)
            calculateInvestmentReturns()
        } else if cleanedValue.isEmpty {
            initialInvestment = 0
            calculateInvestmentReturns()
        }
    }
))
.keyboardType(.numberPad)
.focused($isInvestmentFieldFocused)
.font(.blinkerSemiBold(size: 16))
.foregroundStyle(Color.darkGray)
.frame(maxWidth: .infinity)
.padding(.horizontal, 12)
.padding(.vertical, 12)
.background(Color.white)
.cornerRadius(8)
.overlay(
    RoundedRectangle(cornerRadius: 8)
        .stroke(isInvestmentFieldFocused ? Color.primaryOrange : Color.gray.opacity(0.3), lineWidth: 1)
)
```

**Alternative Approach - Using NumberFormatter for Input:**
```swift
// Create a helper computed property for the text field binding
private var investmentTextFieldText: Binding<String> {
    Binding(
        get: {
            if isInvestmentFieldFocused {
                // Remove formatting when editing
                return String(format: "%.0f", initialInvestment)
            } else {
                // Show formatted when not editing
                return formattedInitialInvestment
            }
        },
        set: { newValue in
            // Parse the input value
            let numericString = newValue.filter { "0123456789".contains($0) }
            if let value = Double(numericString) {
                initialInvestment = value
                calculateInvestmentReturns()
            }
        }
    )
}

// Then use it in the TextField:
TextField("Enter amount", text: investmentTextFieldText)
    .keyboardType(.numberPad)
    .focused($isInvestmentFieldFocused)
    // ... rest of modifiers
```

### Step 2: Implement Plus Button Increment Functionality
**Action:** Update the plus button action to increment the initial investment by the same amount used in InvestmentCalculatorView (100 AED).

**Objective:** Make the plus button functional, incrementing the investment amount and triggering recalculation, matching the behavior of the calculator's increment button.

**Rationale:** The plus button should provide quick access to increment the investment without opening the calculator. It should use the same increment step (100 AED) as the calculator for consistency.

**Example:**
```swift
// Update the add button action in calculatorOverlayButton:
// Add button
Button(action: {
    initialInvestment += 100
    calculateInvestmentReturns()
}) {
    Image(systemName: "plus")
        .font(.system(size: 16, weight: .semibold))
        .foregroundStyle(.white)
        .frame(width: 44, height: 44)
        .background(Color.primaryOrange)
        .cornerRadius(8)
}
```

**Optional Enhancement - Add Decrement Button:**
If the design allows, consider adding a minus button for decrementing:
```swift
// Add minus button before the price field
Button(action: {
    if initialInvestment >= 100 {
        initialInvestment -= 100
        calculateInvestmentReturns()
    }
}) {
    Image(systemName: "minus")
        .font(.system(size: 16, weight: .semibold))
        .foregroundStyle(Color.darkGray)
        .frame(width: 44, height: 44)
        .background(Color.gray.opacity(0.2))
        .cornerRadius(8)
}
```

### Step 3: Add Focus State Management
**Action:** Add `@FocusState` property to PropertyDetailView to manage the text field focus state.

**Objective:** Track when the investment field is focused/editing to switch between formatted and raw display modes.

**Rationale:** `@FocusState` allows us to detect when the user is actively editing the field. When focused, we show the raw number for easier editing. When not focused, we show the formatted currency string.

**Example:**
```swift
// Add to PropertyDetailView state variables (around line 76)
@FocusState private var isInvestmentFieldFocused: Bool

// Use in the TextField as shown in Step 1
```

### Step 4: Handle Keyboard Dismissal
**Action:** Add functionality to dismiss the keyboard when the user taps outside the text field or when they finish editing.

**Objective:** Provide a smooth user experience by automatically dismissing the keyboard when appropriate.

**Rationale:** Users expect the keyboard to dismiss when they tap outside the input field or when they're done editing. We can use `onTapGesture` on the background or detect when focus is lost.

**Example:**
```swift
// Add to the calculatorOverlayButton view:
.onTapGesture {
    // Dismiss keyboard when tapping outside the text field
    if isInvestmentFieldFocused {
        isInvestmentFieldFocused = false
    }
}

// Or add to the main view's background:
.onTapGesture {
    isInvestmentFieldFocused = false
}
```

**Alternative - Use toolbar with Done button:**
```swift
// Add toolbar to TextField for number pad
.toolbar {
    ToolbarItemGroup(placement: .keyboard) {
        Spacer()
        Button("Done") {
            isInvestmentFieldFocused = false
        }
    }
}
```

### Step 5: Sync Overlay Changes with Calculator
**Action:** Ensure that changes made in the overlay (via plus button or manual input) are reflected in the calculator when it opens.

**Objective:** Maintain state consistency between the overlay and the calculator view.

**Rationale:** When users modify the investment amount in the overlay, those changes should be visible when they open the calculator. Since both use the same `initialInvestment` state variable, this should work automatically, but we need to ensure `calculateInvestmentReturns()` is called after any change.

**Example:**
```swift
// The plus button already calls calculateInvestmentReturns()
// The TextField binding also calls calculateInvestmentReturns()
// This ensures the calculator will show updated values when opened

// Verify that opening the calculator uses current state:
Button(action: {
    calculateInvestmentReturns()  // Recalculate with current values
    showCalculator = true
}) {
    // ... calculator button
}
```

### Step 6: Add Input Validation
**Action:** Add validation to ensure the investment amount stays within reasonable bounds and handles edge cases.

**Objective:** Prevent invalid input (negative numbers, extremely large values) and provide a smooth editing experience.

**Rationale:** Users might enter invalid values or try to delete all characters. We should handle these cases gracefully and ensure the value remains valid.

**Example:**
```swift
// In the TextField binding setter:
set: { newValue in
    // Remove all non-numeric characters
    let numericString = newValue.filter { "0123456789".contains($0) }
    
    if numericString.isEmpty {
        initialInvestment = 0
    } else if let value = Double(numericString) {
        // Set reasonable bounds (e.g., 0 to 100 million)
        initialInvestment = max(0, min(value, 100_000_000))
    }
    
    calculateInvestmentReturns()
}
```

### Step 7: Improve Visual Feedback
**Action:** Add visual feedback when the field is focused (e.g., border color change, subtle animation).

**Objective:** Provide clear visual indication that the field is editable and currently being edited.

**Rationale:** Visual feedback helps users understand the interactive state of the field and improves the overall user experience.

**Example:**
```swift
// Already included in Step 1 example:
.overlay(
    RoundedRectangle(cornerRadius: 8)
        .stroke(
            isInvestmentFieldFocused ? Color.primaryOrange : Color.gray.opacity(0.3),
            lineWidth: isInvestmentFieldFocused ? 2 : 1
        )
)
.animation(.easeInOut(duration: 0.2), value: isInvestmentFieldFocused)
```

## Final Notes

- The plus button should increment by 100 AED, matching the calculator's increment step
- The input field should accept numeric input via keyboard
- When editing, show raw number; when not editing, show formatted currency
- Changes should trigger recalculation automatically
- Keyboard should dismiss when appropriate (tap outside or Done button)
- Input validation should prevent invalid values
- Visual feedback should indicate when the field is focused/editing
- State should sync between overlay and calculator view
- Consider adding a minus button if design allows for better UX
- The TextField should use `.keyboardType(.numberPad)` for numeric input
- Format the displayed value using NumberFormatter with AED currency code
- Ensure the field maintains proper styling consistent with the design system

