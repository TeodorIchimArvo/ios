# Implement Cart View and Integration

## Context

Implement a shopping cart view for property investments based on the provided screenshot design. The cart should allow users to add properties with custom investment amounts, adjust quantities, and proceed to checkout. Additionally, integrate the cart functionality with the calculator overlay's plus button and the cart button in PropertyDetailView.

**Key Files:**
- `Arvo/Arvo/Properties/PropertyDetailView.swift` - Main view where cart button exists and calculator overlay is implemented
- `Arvo/Arvo/Properties/Models/` - Where cart item model should be created
- `DesignSystem/Sources/DesignSystem/Components/` - Where cart view components should be created
- `DesignSystem/Sources/DesignSystem/Components/PropertyCard/PropertyCardModel.swift` - Reference for property structure

## Instructions

### Step 1: Create Cart Item Model
**Action:** Create a `CartItem` model to represent properties added to the cart with their investment details.

**Objective:** Define the data structure for cart items, including property information, investment amount, annual income, and bricks points.

**Rationale:** Cart items need to store property details along with user-selected investment amounts. Each item should be identifiable and contain all information needed to display in the cart view and calculate totals.

**Example:**
```swift
// Create new file: Arvo/Arvo/Properties/Models/CartItem.swift
//
//  CartItem.swift
//  Arvo
//
//  Created by Farid Shabonov on [DATE].
//

import Foundation
import DesignSystem

struct CartItem: Identifiable, Hashable {
    let id: UUID
    let propertyId: UUID
    let propertyName: String
    let propertyImageURL: String?  // First image URL or nil
    let propertyImageName: String?  // Fallback to image name if URL not available
    let investmentAmount: Double
    let annualIncome: Double  // Calculated based on investment amount and yield
    let bricksPoints: Int  // Calculated based on investment amount
    let investmentStrategy: InvestmentStrategy  // For leaf icon display
    
    // Computed properties
    var formattedInvestmentAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: investmentAmount)) ?? "AED \(Int(investmentAmount))"
    }
    
    var formattedAnnualIncome: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: annualIncome)) ?? "AED \(Int(annualIncome))"
    }
    
    init(
        propertyId: UUID,
        propertyName: String,
        propertyImageURL: String?,
        propertyImageName: String? = nil,
        investmentAmount: Double,
        annualIncome: Double,
        bricksPoints: Int,
        investmentStrategy: InvestmentStrategy
    ) {
        self.id = UUID()
        self.propertyId = propertyId
        self.propertyName = propertyName
        self.propertyImageURL = propertyImageURL
        self.propertyImageName = propertyImageName
        self.investmentAmount = investmentAmount
        self.annualIncome = annualIncome
        self.bricksPoints = bricksPoints
        self.investmentStrategy = investmentStrategy
    }
    
    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: CartItem, rhs: CartItem) -> Bool {
        lhs.id == rhs.id
    }
}
```

### Step 2: Create Cart Manager/Store
**Action:** Create a singleton `CartManager` to manage cart items across the app.

**Objective:** Provide a centralized way to add, remove, update, and access cart items, with observable state for UI updates.

**Rationale:** Cart state needs to be shared across multiple views (PropertyDetailView, CartView, etc.). Using a singleton with `@Published` properties allows multiple views to observe and react to cart changes.

**Example:**
```swift
// Create new file: Arvo/Arvo/Properties/Managers/CartManager.swift
//
//  CartManager.swift
//  Arvo
//
//  Created by Farid Shabonov on [DATE].
//

import Foundation
import Combine
import DesignSystem

class CartManager: ObservableObject {
    static let shared = CartManager()
    
    @Published var items: [CartItem] = []
    
    private init() {}
    
    var totalInvestment: Double {
        items.reduce(0) { $0 + $1.investmentAmount }
    }
    
    var itemCount: Int {
        items.count
    }
    
    func addItem(_ item: CartItem) {
        // Check if property already exists in cart
        if let existingIndex = items.firstIndex(where: { $0.propertyId == item.propertyId }) {
            // Update existing item's investment amount
            var updatedItem = items[existingIndex]
            updatedItem = CartItem(
                propertyId: updatedItem.propertyId,
                propertyName: updatedItem.propertyName,
                propertyImageURL: updatedItem.propertyImageURL,
                propertyImageName: updatedItem.propertyImageName,
                investmentAmount: updatedItem.investmentAmount + item.investmentAmount,
                annualIncome: updatedItem.annualIncome + item.annualIncome,
                bricksPoints: updatedItem.bricksPoints + item.bricksPoints,
                investmentStrategy: updatedItem.investmentStrategy
            )
            items[existingIndex] = updatedItem
        } else {
            // Add new item
            items.append(item)
        }
    }
    
    func removeItem(_ item: CartItem) {
        items.removeAll { $0.id == item.id }
    }
    
    func removeItem(byPropertyId propertyId: UUID) {
        items.removeAll { $0.propertyId == propertyId }
    }
    
    func updateInvestmentAmount(for itemId: UUID, newAmount: Double) {
        guard let index = items.firstIndex(where: { $0.id == itemId }) else { return }
        var item = items[index]
        
        // Recalculate annual income and bricks points based on new amount
        // Assuming 5% annual yield for calculation (adjust based on actual property yield)
        let annualYield = 0.05
        let newAnnualIncome = newAmount * annualYield
        let newBricksPoints = Int(newAmount / 100)  // 1 point per 100 AED (adjust as needed)
        
        item = CartItem(
            propertyId: item.propertyId,
            propertyName: item.propertyName,
            propertyImageURL: item.propertyImageURL,
            propertyImageName: item.propertyImageName,
            investmentAmount: newAmount,
            annualIncome: newAnnualIncome,
            bricksPoints: newBricksPoints,
            investmentStrategy: item.investmentStrategy
        )
        items[index] = item
    }
    
    func clearCart() {
        items.removeAll()
    }
    
    func isPropertyInCart(propertyId: UUID) -> Bool {
        items.contains { $0.propertyId == propertyId }
    }
}
```

### Step 3: Create Cart View Component
**Action:** Create a `CartView` component matching the screenshot design with header, cart items list, and checkout footer.

**Objective:** Implement a full-screen cart view that displays all cart items with their details, allows quantity adjustment, and shows total investment with checkout button.

**Rationale:** The cart view needs to match the design exactly, showing property thumbnails, investment amounts with increment/decrement controls, annual income, bricks points, and a fixed checkout footer.

**Example:**
```swift
// Create new file: Arvo/Arvo/Properties/Cart/CartView.swift
//
//  CartView.swift
//  Arvo
//
//  Created by Farid Shabonov on [DATE].
//

import SwiftUI
import DesignSystem

struct CartView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var cartManager = CartManager.shared
    @State private var showClearAllConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                // Main content
                ScrollView {
                    VStack(spacing: 16) {
                        // Cart items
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
                
                // Fixed checkout footer
                if !cartManager.items.isEmpty {
                    checkoutFooter
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack {
                        Text("My Cart")
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundStyle(Color.black)
                        
                        // Badge with count
                        Text("\(cartManager.itemCount)")
                            .font(.blinkerSemiBold(size: 12))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.gray)
                            .cornerRadius(12)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "arrow.left")
                            .foregroundStyle(Color.black)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Text("All")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.black)
                        
                        Button(action: {
                            showClearAllConfirmation = true
                        }) {
                            Image(systemName: "trash")
                                .foregroundStyle(Color.black)
                        }
                    }
                }
            }
            .alert("Clear All Items?", isPresented: $showClearAllConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Clear All", role: .destructive) {
                    cartManager.clearCart()
                }
            } message: {
                Text("Are you sure you want to remove all items from your cart?")
            }
        }
    }
    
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
}

// MARK: - Cart Item Row
struct CartItemRow: View {
    let item: CartItem
    @StateObject private var cartManager = CartManager.shared
    @State private var investmentAmount: Double
    
    init(item: CartItem) {
        self.item = item
        self._investmentAmount = State(initialValue: item.investmentAmount)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Property image thumbnail
            ZStack(alignment: .topLeading) {
                // Property image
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
                
                // Green leaf icon
                LeafIcon(
                    iconName: item.investmentStrategy.iconName,
                    color: item.investmentStrategy.color,
                    imageOffset: CGPoint(x: -4, y: -2)
                )
                .padding(8)
            }
            .frame(width: 80, height: 80)
            .cornerRadius(8)
            .clipped()
            
            // Property details
            VStack(alignment: .leading, spacing: 8) {
                // Property title
                Text(item.propertyName)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.black)
                    .lineLimit(2)
                
                // Annual Income and Bricks Points row
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Annual Income")
                            .font(.blinker(size: 10))
                            .foregroundStyle(Color.gray)
                        Text(item.formattedAnnualIncome)
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.black)
                    }
                    
                    HStack(spacing: 4) {
                        // Orange square icon for bricks points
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
                HStack(spacing: 8) {
                    Text("Investment Amount")
                        .font(.blinker(size: 10))
                        .foregroundStyle(Color.gray)
                    
                    Spacer()
                    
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
                        .frame(minWidth: 80)
                        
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
            
            Spacer()
            
            // Delete button
            Button(action: {
                cartManager.removeItem(item)
            }) {
                Image(systemName: "trash")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.gray)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Property Image Placeholder
struct PropertyImagePlaceholder: View {
    var body: some View {
        ZStack {
            Color.gray.opacity(0.2)
            Image(systemName: "house.fill")
                .font(.system(size: 24))
                .foregroundStyle(Color.gray)
        }
    }
}
```

### Step 4: Add Cart State to PropertyDetailView
**Action:** Add cart state management and presentation to PropertyDetailView.

**Objective:** Add state variable to control cart view presentation and observe cart manager for badge count updates.

**Rationale:** PropertyDetailView needs to present the cart view when the cart button is tapped, and observe cart changes to update the badge count dynamically.

**Example:**
```swift
// Add to PropertyDetailView state variables (around line 77):
@StateObject private var cartManager = CartManager.shared
@State private var showCart: Bool = false

// Update cart button (around line 387):
CircledButton(type: .cart, badgeCount: cartManager.itemCount) {
    showCart = true
}

// Add cart sheet presentation (after chart popup, around line 273):
.sheet(isPresented: $showCart) {
    CartView()
}
```

### Step 5: Change Plus Button to Add to Cart
**Action:** Update the plus button in the calculator overlay to add the property to cart instead of incrementing the investment amount.

**Objective:** When users tap the plus button, add the current property with the investment amount from the input field to the cart.

**Rationale:** The plus button should add the property to the shopping cart with the investment amount shown in the input field, allowing users to quickly add properties to their cart for checkout.

**Example:**
```swift
// Update the add button in calculatorOverlayButton (around line 456):
// Add button
Button(action: {
    // Dismiss keyboard if focused
    isInvestmentFieldFocused = false
    
    // Add property to cart with current investment amount
    guard let property = viewModel.property,
          let propertyCard = propertyCard else { return }
    
    // Calculate annual income based on property's yield
    let annualYield = property.annualGrossYield / 100.0
    let annualIncome = initialInvestment * annualYield
    
    // Calculate bricks points (adjust formula as needed - example: 1 point per 100 AED)
    let bricksPoints = Int(initialInvestment / 100)
    
    // Get first image URL or name
    let imageURL = property.images.first
    let imageName = propertyCard.imageURLs.first ?? propertyCard.imageNames.first
    
    let cartItem = CartItem(
        propertyId: property.id,
        propertyName: property.name,
        propertyImageURL: imageURL,
        propertyImageName: imageName,
        investmentAmount: initialInvestment,
        annualIncome: annualIncome,
        bricksPoints: bricksPoints,
        investmentStrategy: propertyCard.investmentStrategy
    )
    
    cartManager.addItem(cartItem)
    
    // Optional: Show confirmation or haptic feedback
    // You could add a toast notification or haptic feedback here
}) {
    Image(systemName: "plus")
        .font(.system(size: 16, weight: .semibold))
        .foregroundStyle(.white)
        .frame(width: 44, height: 44)
        .background(Color.primaryOrange)
        .cornerRadius(8)
}
```

### Step 6: Calculate Annual Income and Bricks Points
**Action:** Implement calculation logic for annual income and bricks points when adding items to cart.

**Objective:** Calculate annual income based on investment amount and property yield, and calculate bricks points based on investment amount.

**Rationale:** Cart items need accurate annual income (based on property's yield) and bricks points (reward points system). These should be calculated when adding items and updated when investment amount changes.

**Example:**
```swift
// In CartManager, update the calculation methods:
func calculateAnnualIncome(investmentAmount: Double, annualYield: Double) -> Double {
    return investmentAmount * (annualYield / 100.0)
}

func calculateBricksPoints(investmentAmount: Double) -> Int {
    // Example: 1 point per 100 AED invested
    // Adjust this formula based on actual business rules
    return Int(investmentAmount / 100.0)
}

// Update addItem to use these calculations:
func addItem(
    propertyId: UUID,
    propertyName: String,
    propertyImageURL: String?,
    propertyImageName: String?,
    investmentAmount: Double,
    annualYield: Double,
    investmentStrategy: InvestmentStrategy
) {
    let annualIncome = calculateAnnualIncome(investmentAmount: investmentAmount, annualYield: annualYield)
    let bricksPoints = calculateBricksPoints(investmentAmount: investmentAmount)
    
    let newItem = CartItem(
        propertyId: propertyId,
        propertyName: propertyName,
        propertyImageURL: propertyImageURL,
        propertyImageName: propertyImageName,
        investmentAmount: investmentAmount,
        annualIncome: annualIncome,
        bricksPoints: bricksPoints,
        investmentStrategy: investmentStrategy
    )
    
    // Check if property already exists and update or add
    if let existingIndex = items.firstIndex(where: { $0.propertyId == propertyId }) {
        // Update existing item
        var existing = items[existingIndex]
        let updatedItem = CartItem(
            propertyId: existing.propertyId,
            propertyName: existing.propertyName,
            propertyImageURL: existing.propertyImageURL,
            propertyImageName: existing.propertyImageName,
            investmentAmount: existing.investmentAmount + investmentAmount,
            annualIncome: existing.annualIncome + annualIncome,
            bricksPoints: existing.bricksPoints + bricksPoints,
            investmentStrategy: existing.investmentStrategy
        )
        items[existingIndex] = updatedItem
    } else {
        items.append(newItem)
    }
}
```

### Step 7: Update Cart Item Investment Amount Calculation
**Action:** Ensure that when investment amount is updated in cart, annual income and bricks points are recalculated.

**Objective:** When users adjust investment amount using +/- buttons in cart, recalculate annual income and bricks points based on the new amount.

**Rationale:** Annual income and bricks points depend on investment amount. When the amount changes, these values must be recalculated to maintain accuracy.

**Example:**
```swift
// Update CartManager.updateInvestmentAmount:
func updateInvestmentAmount(for itemId: UUID, newAmount: Double, annualYield: Double) {
    guard let index = items.firstIndex(where: { $0.id == itemId }) else { return }
    var item = items[index]
    
    // Recalculate based on new amount
    let newAnnualIncome = calculateAnnualIncome(investmentAmount: newAmount, annualYield: annualYield)
    let newBricksPoints = calculateBricksPoints(investmentAmount: newAmount)
    
    item = CartItem(
        propertyId: item.propertyId,
        propertyName: item.propertyName,
        propertyImageURL: item.propertyImageURL,
        propertyImageName: item.propertyImageName,
        investmentAmount: newAmount,
        annualIncome: newAnnualIncome,
        bricksPoints: newBricksPoints,
        investmentStrategy: item.investmentStrategy
    )
    items[index] = item
}

// Update CartItemRow to pass annualYield:
struct CartItemRow: View {
    let item: CartItem
    let annualYield: Double  // Add this property
    // ... rest of implementation
    
    // In minus/plus button actions:
    cartManager.updateInvestmentAmount(for: item.id, newAmount: investmentAmount, annualYield: annualYield)
}
```

**Note:** You'll need to store the annual yield in the CartItem model or retrieve it from the property when updating.

### Step 8: Handle Empty Cart State
**Action:** Add an empty state view for when the cart is empty.

**Objective:** Display a helpful message when the cart has no items, guiding users to add properties.

**Rationale:** When the cart is empty, users should see a clear message indicating the cart is empty and how to add items.

**Example:**
```swift
// In CartView body:
if cartManager.items.isEmpty {
    VStack(spacing: 16) {
        Image(systemName: "cart")
            .font(.system(size: 60))
            .foregroundStyle(Color.gray.opacity(0.5))
        
        Text("Your cart is empty")
            .font(.blinkerSemiBold(size: 18))
            .foregroundStyle(Color.black)
        
        Text("Add properties to your cart to get started")
            .font(.blinker(size: 14))
            .foregroundStyle(Color.gray)
            .multilineTextAlignment(.center)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
} else {
    // Existing cart items list
}
```

## Final Notes

- Cart items should store property ID, name, image, investment amount, annual income, and bricks points
- CartManager should be a singleton ObservableObject for shared state
- Plus button in calculator overlay should add property to cart with current investment amount
- Cart button badge count should update dynamically based on cart item count
- Cart view should match the screenshot design exactly
- Investment amount adjustments in cart should recalculate annual income and bricks points
- Annual income calculation should use property's actual yield percentage
- Bricks points calculation formula should be defined (example: 1 point per 100 AED)
- Cart should handle duplicate properties by updating investment amount
- Checkout button should be functional (implementation depends on checkout flow requirements)
- Cart view should be presented as a sheet from PropertyDetailView
- All currency formatting should use AED consistently
- Property images should load from URLs or fallback to image names
- Leaf icon should display based on investment strategy

