# Fix Cart UI Alignment to Match Design

## Context

The cart view UI needs to be updated to exactly match the provided design screenshot. The current implementation has layout and styling differences that need to be corrected to achieve pixel-perfect alignment with the design.

**Key Files:**
- `Arvo/Arvo/Properties/Cart/CartView.swift` - Main cart view component
- `Arvo/Arvo/Properties/Models/CartItem.swift` - Cart item model

## Instructions

### Step 1: Fix Header Layout and Styling
**Action:** Update the cart header to match the exact design layout and styling.

**Objective:** Ensure the header displays "My Cart" with a gray pill-shaped badge showing the item count, and "All" text with trash icon positioned correctly.

**Rationale:** The header needs precise alignment and styling to match the design. The badge should be gray (not the current color), and the layout should match exactly.

**Example:**
```swift
// Update toolbar in CartView (around line 60):
.toolbar {
    ToolbarItem(placement: .principal) {
        HStack(spacing: 8) {
            Text("My Cart")
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.black)
            
            // Badge with count - gray pill shape
            Text("\(cartManager.itemCount)")
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.gray)  // Ensure gray background
                .cornerRadius(12)  // Pill shape
        }
    }
    
    ToolbarItem(placement: .navigationBarLeading) {
        Button(action: { dismiss() }) {
            Image(systemName: "arrow.left")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.black)
        }
    }
    
    ToolbarItem(placement: .navigationBarTrailing) {
        HStack(spacing: 12) {
            Text("All")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.black)
            
            Button(action: {
                showClearAllConfirmation = true
            }) {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.black)
            }
        }
    }
}
```

**Note:** Ensure the badge is gray (Color.gray) and has proper padding to create a pill shape. The spacing between "All" and trash icon should be 12 points.

### Step 2: Fix Cart Item Row Layout
**Action:** Update the cart item row layout to match the exact design structure and spacing.

**Objective:** Ensure proper alignment of thumbnail, title, annual income, bricks points, investment amount controls, and delete button to match the design exactly.

**Rationale:** The current layout may have incorrect spacing, alignment, or sizing. The design shows a specific structure that needs to be replicated precisely.

**Example:**
```swift
// Update CartItemRow body (around line 120):
var body: some View {
    HStack(alignment: .top, spacing: 12) {
        // Property image thumbnail - square 80x80
        ZStack(alignment: .topLeading) {
            // Property image
            Group {
                if let imageURL = item.propertyImageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty, .failure:
                            PropertyImagePlaceholder()
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        @unknown default:
                            PropertyImagePlaceholder()
                        }
                    }
                } else if let imageName = item.propertyImageName {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    PropertyImagePlaceholder()
                }
            }
            
            // Green leaf icon - positioned at top-left with padding
            LeafIcon(
                iconName: item.investmentStrategy.iconName,
                color: item.investmentStrategy.color,
                imageOffset: CGPoint(x: -4, y: -2)
            )
            .padding(8)
        }
        .frame(width: 80, height: 80)  // Exact square size
        .cornerRadius(8)
        .clipped()
        
        // Property details - takes remaining space
        VStack(alignment: .leading, spacing: 8) {
            // Property title row with delete button
            HStack(alignment: .top) {
                // Property title
                Text(item.propertyName)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.black)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // Delete button - aligned with title
                Button(action: {
                    cartManager.removeItem(item)
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.gray)
                }
                .padding(.leading, 8)
            }
            
            // Annual Income and Bricks Points row
            HStack(spacing: 16) {
                // Annual Income
                VStack(alignment: .leading, spacing: 2) {
                    Text("Annual Income")
                        .font(.blinker(size: 10))
                        .foregroundStyle(Color.gray)
                    CurrencyText.semiBold(
                        value: item.annualIncome,
                        size: 14,
                        color: .black
                    )
                }
                
                // Bricks Points with orange square icon
                HStack(spacing: 4) {
                    // Orange square icon
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.primaryOrange)
                        .frame(width: 12, height: 12)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Bricks Points")
                            .font(.blinker(size: 10))
                            .foregroundStyle(Color.gray)
                        Text("\(item.bricksPoints) pts")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.black)
                    }
                }
            }
            
            // Investment Amount with +/- controls
            VStack(alignment: .leading, spacing: 4) {
                Text("Investment Amount")
                    .font(.blinker(size: 10))
                    .foregroundStyle(Color.gray)
                
                HStack(spacing: 8) {
                    // Minus button
                    Button(action: {
                        if investmentAmount >= 100 {
                            investmentAmount -= 100
                            cartManager.updateInvestmentAmount(for: item.id, newAmount: investmentAmount)
                        }
                    }) {
                        Image(systemName: "minus")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.darkGray)
                            .frame(width: 32, height: 32)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(6)
                    }
                    
                    // Investment amount display
                    CurrencyText.semiBold(
                        value: investmentAmount,
                        size: 14,
                        color: .black
                    )
                    .frame(minWidth: 80, alignment: .center)
                    
                    // Plus button
                    Button(action: {
                        investmentAmount += 100
                        cartManager.updateInvestmentAmount(for: item.id, newAmount: investmentAmount)
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.darkGray)
                            .frame(width: 32, height: 32)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
            }
        }
    }
    .padding(16)
    .background(Color.white)
    .cornerRadius(12)
    .overlay(
        RoundedRectangle(cornerRadius: 12)
            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
    )
    .onChange(of: item.investmentAmount) { _, newValue in
        investmentAmount = newValue
    }
}
```

**Key Changes:**
- Delete button moved to be aligned with title (not at far right)
- Title and delete button in same HStack
- Investment Amount label moved above the controls (not inline)
- Proper spacing between elements (8 points for VStack, 12 for HStack)
- Thumbnail exactly 80x80 square
- Border color should be gray.opacity(0.2)

### Step 3: Fix Currency Display Format
**Action:** Ensure currency displays use the Dirham symbol (Đ) format as shown in the design, not "AED".

**Objective:** Match the currency format shown in the design where amounts display as "Đ 6,000" instead of "AED 6,000".

**Rationale:** The design shows "Đ" symbol for Dirham, which should match the CurrencyText component's dirhamSign icon display.

**Example:**
```swift
// CurrencyText already uses Image.dirhamSign which should display as Đ
// Verify that CurrencyText is displaying correctly with the dirham icon
// The format should show: Đ 6,000 (with icon + number)

// If CurrencyText is not displaying correctly, check:
// 1. Image.dirhamSign is properly defined
// 2. CurrencyText iconPosition is set to .leading
// 3. The icon is visible and properly sized
```

**Note:** CurrencyText should automatically display the Dirham icon. If it's showing "AED" text instead, we may need to verify the CurrencyText implementation or use a different approach.

### Step 4: Fix Checkout Footer Layout
**Action:** Update the checkout footer to match the exact design layout and styling.

**Objective:** Ensure the footer displays "Total Investment" label with large bold amount, and checkout button with arrow icon positioned correctly.

**Rationale:** The footer needs proper spacing, typography, and button styling to match the design exactly.

**Example:**
```swift
// Update checkoutFooter in CartView (around line 90):
private var checkoutFooter: some View {
    HStack(spacing: 16) {
        VStack(alignment: .leading, spacing: 4) {
            Text("Total Investment")
                .font(.blinker(size: 14))
                .foregroundStyle(Color.gray)
            
            CurrencyText.semiBold(
                value: cartManager.totalInvestment,
                size: 24,
                color: .black
            )
        }
        
        Spacer()
        
        Button(action: {
            // Handle checkout
        }) {
            HStack(spacing: 8) {
                Text("Checkout")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(.white)
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(Color.primaryOrange)
            .cornerRadius(12)
        }
    }
    .padding(16)
    .background(Color.white)
    .cornerRadius(12)
    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: -4)
    .padding(.horizontal, 16)
    .padding(.bottom, 8)
}
```

**Key Points:**
- Total Investment label should be gray, size 14
- Amount should be large (size 24), semiBold, black
- Checkout button should be orange with white text and arrow icon
- Proper padding and shadow for elevation effect
- Footer should be fixed at bottom with proper spacing

### Step 5: Fix Spacing and Padding
**Action:** Ensure all spacing, padding, and margins match the design exactly.

**Objective:** Verify that spacing between elements, card padding, and overall layout spacing matches the design precisely.

**Rationale:** Proper spacing is crucial for visual alignment. The design shows specific spacing that needs to be replicated.

**Example:**
```swift
// In CartView body, ensure proper spacing:
ScrollView {
    VStack(spacing: 16) {  // 16 points between cart items
        ForEach(cartManager.items) { item in
            CartItemRow(item: item)
        }
        
        // Bottom spacing for fixed footer
        Color.clear
            .frame(height: 100)  // Ensure enough space for footer
    }
    .padding(.horizontal, 16)  // 16 points horizontal padding
    .padding(.top, 16)  // 16 points top padding
}

// In CartItemRow, ensure proper padding:
.padding(16)  // 16 points padding inside card

// Ensure proper spacing in nested VStacks:
VStack(alignment: .leading, spacing: 8) {  // 8 points between title, income, investment
    // Title row
    // Annual Income row
    // Investment Amount row
}
```

### Step 6: Fix Typography and Font Sizes
**Action:** Ensure all text uses the correct font sizes and weights as shown in the design.

**Objective:** Match font sizes for titles, labels, values, and buttons exactly as shown in the design.

**Rationale:** Typography is a key visual element. Font sizes and weights need to match the design precisely.

**Example:**
```swift
// Property title:
.font(.blinkerSemiBold(size: 14))  // SemiBold, size 14

// Labels (Annual Income, Bricks Points, Investment Amount):
.font(.blinker(size: 10))  // Regular, size 10

// Values (amounts, points):
.font(.blinkerSemiBold(size: 14))  // SemiBold, size 14

// Total Investment label:
.font(.blinker(size: 14))  // Regular, size 14

// Total Investment amount:
.font(.blinkerSemiBold(size: 24))  // SemiBold, size 24

// Checkout button text:
.font(.blinkerSemiBold(size: 16))  // SemiBold, size 16
```

### Step 7: Fix Colors and Styling
**Action:** Ensure all colors match the design exactly, including backgrounds, text colors, borders, and button colors.

**Objective:** Match the exact color scheme shown in the design for all UI elements.

**Rationale:** Colors need to match the design exactly for visual consistency.

**Example:**
```swift
// Card background:
.background(Color.white)

// Card border:
.overlay(
    RoundedRectangle(cornerRadius: 12)
        .stroke(Color.gray.opacity(0.2), lineWidth: 1)  // Light gray border
)

// Label text color:
.foregroundStyle(Color.gray)  // Gray for labels

// Value text color:
.foregroundStyle(Color.black)  // Black for values

// Button background:
.background(Color.gray.opacity(0.1))  // Light gray for +/- buttons

// Checkout button:
.background(Color.primaryOrange)  // Orange background
.foregroundStyle(.white)  // White text

// Badge background:
.background(Color.gray)  // Gray badge
.foregroundStyle(.white)  // White text
```

### Step 8: Fix Delete Button Position
**Action:** Move the delete button to be aligned with the property title, not at the far right of the card.

**Objective:** Position the delete button next to the title as shown in the design.

**Rationale:** The design shows the delete button aligned with the title, not at the far right edge of the card.

**Example:**
```swift
// In CartItemRow, update title section:
HStack(alignment: .top) {
    // Property title - takes available space
    Text(item.propertyName)
        .font(.blinkerSemiBold(size: 14))
        .foregroundStyle(Color.black)
        .lineLimit(2)
        .frame(maxWidth: .infinity, alignment: .leading)
    
    // Delete button - aligned with title
    Button(action: {
        cartManager.removeItem(item)
    }) {
        Image(systemName: "trash")
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(Color.gray)
    }
    .padding(.leading, 8)
}
```

**Note:** The delete button should be in the same HStack as the title, not in a separate Spacer() section.

### Step 9: Fix Investment Amount Controls Layout
**Action:** Ensure the investment amount controls (minus, amount, plus) are properly aligned and styled.

**Objective:** Match the exact layout of the investment amount controls as shown in the design.

**Rationale:** The controls need proper spacing, sizing, and alignment to match the design.

**Example:**
```swift
// Investment Amount section:
VStack(alignment: .leading, spacing: 4) {
    Text("Investment Amount")
        .font(.blinker(size: 10))
        .foregroundStyle(Color.gray)
    
    HStack(spacing: 8) {
        // Minus button
        Button(action: {
            if investmentAmount >= 100 {
                investmentAmount -= 100
                cartManager.updateInvestmentAmount(for: item.id, newAmount: investmentAmount)
            }
        }) {
            Image(systemName: "minus")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.darkGray)
                .frame(width: 32, height: 32)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(6)
        }
        
        // Investment amount display - centered
        CurrencyText.semiBold(
            value: investmentAmount,
            size: 14,
            color: .black
        )
        .frame(minWidth: 80)
        .multilineTextAlignment(.center)
        
        // Plus button
        Button(action: {
            investmentAmount += 100
            cartManager.updateInvestmentAmount(for: item.id, newAmount: investmentAmount)
        }) {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.darkGray)
                .frame(width: 32, height: 32)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(6)
        }
    }
}
```

**Key Points:**
- Label should be above the controls (not inline)
- Buttons should be 32x32 with rounded corners
- Amount should be centered between buttons
- Proper spacing (8 points) between elements

### Step 10: Verify Overall Layout Structure
**Action:** Verify that the overall layout structure matches the design, including scrollable content area and fixed footer.

**Objective:** Ensure the cart view has proper scrollable content with fixed footer overlay.

**Rationale:** The design shows a scrollable list with a fixed footer. This structure needs to be implemented correctly.

**Example:**
```swift
// In CartView body:
ZStack(alignment: .bottom) {
    // Scrollable content
    ScrollView {
        VStack(spacing: 16) {
            ForEach(cartManager.items) { item in
                CartItemRow(item: item)
            }
            
            // Bottom spacing for fixed footer
            Color.clear
                .frame(height: 100)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    // Fixed footer overlay
    if !cartManager.items.isEmpty {
        checkoutFooter
    }
}
```

**Note:** The footer should overlay the scrollable content and remain fixed at the bottom. Ensure proper spacing so content doesn't get hidden behind the footer.

## Final Notes

- All spacing should be exact: 8 points for VStack spacing, 12 points for HStack spacing, 16 points for card padding
- Thumbnail should be exactly 80x80 square
- Delete button should be aligned with title, not at far right
- Investment Amount label should be above controls, not inline
- Currency should display with Dirham icon (Đ), not "AED" text
- Badge should be gray pill-shaped
- All font sizes and weights must match exactly
- Colors must match the design (white cards, gray borders, orange buttons)
- Footer should be fixed at bottom with proper shadow
- Overall layout should match the design pixel-perfect

