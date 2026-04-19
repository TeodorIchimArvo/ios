# PropertyAnnotationCard

A pixel-perfect map annotation card component designed from Figma specifications.

## Overview

`PropertyAnnotationCard` is a reusable SwiftUI component that displays property information on map markers. It includes:
- Property specifications (bedrooms, bathrooms, etc.)
- Rental return percentage
- Price growth percentage
- Custom pointer triangle
- Drop shadow

## Components

### PropertyAnnotationCard (SwiftUI)

Pure SwiftUI component for use in SwiftUI views.

```swift
import DesignSystem

// With formatted strings
PropertyAnnotationCard(
    title: "1 Bed | 2 baths",
    rentalReturn: "6.44%",
    priceGrowth: "+12%",
    width: 160
)

// With numeric values (automatic formatting)
PropertyAnnotationCard(
    title: "2 Bed | 3 baths",
    rentalReturnPercent: 7.25,
    priceGrowthPercent: 15,
    width: 160
)
```

### PropertyAnnotationCardView (UIKit)

UIKit wrapper for integration with MapTiler or other UIKit-based map frameworks.

```swift
import DesignSystem

// Create the annotation view
let annotationView = PropertyAnnotationCardView(
    title: "1 Bed | 2 baths",
    rentalReturnPercent: 6.44,
    priceGrowthPercent: 12,
    width: 160
)

// Add to your map or view hierarchy
mapView.addSubview(annotationView)
```

## Design Specifications

From Figma design:

- **Card Height**: 72pt
- **Corner Radius**: 6pt
- **Triangle Height**: 5pt
- **Triangle Width**: 10pt
- **Horizontal Padding**: 12pt
- **Vertical Padding**: 8pt
- **Line Spacing**: 4pt
- **Shadow**: Radius 6pt, Opacity 0.25

### Typography

- **Title**: Blinker SemiBold 12pt
- **Labels**: Blinker Regular 10pt
- **Values**: Blinker SemiBold 10pt

### Colors

- **Title**: `.darkGray`
- **Labels**: `.secondaryGray`
- **Values**: `.secondaryGreen2`
- **Background**: White with shadow
- **Pointer**: White triangle

## Width Sizing

- **Minimum**: 120pt
- **Default**: 142pt
- **Maximum**: 250pt

Pass the desired width to the initializer, or use the default.

## Integration Examples

### SwiftUI Map Integration

```swift
import SwiftUI
import MapKit
import DesignSystem

struct MapView: View {
    var body: some View {
        ZStack {
            Map()

            // Place annotations
            PropertyAnnotationCard(
                title: "1 Bed | 2 baths",
                rentalReturnPercent: 6.44,
                priceGrowthPercent: 12,
                width: 160
            )
            .position(x: 100, y: 200)
        }
    }
}
```

### MapTiler Integration (UIKit)

Replace the existing `PropertyAnnotationView` with the new design:

```swift
import MapTilerSDK
import DesignSystem

class NewPropertyAnnotationView: MTCustomAnnotationView {
    private let propertyCard: PropertyCardModel
    private let cardView: PropertyAnnotationCardView

    init(propertyCard: PropertyCardModel, onTap: @escaping () -> Void) {
        self.propertyCard = propertyCard

        // Create card view with DesignSystem component
        self.cardView = PropertyAnnotationCardView(
            title: "\(propertyCard.bedrooms) Bed | \(propertyCard.bathrooms) baths",
            rentalReturnPercent: propertyCard.rentalYield,
            priceGrowthPercent: propertyCard.capitalAppreciation,
            width: 160
        )

        let size = CGSize(width: 160, height: 77) // 72 + 5 for triangle
        let yOffset = -(77 + 5)
        let offset = MTPoint(x: 0, y: yOffset)

        super.init(size: size, coordinates: propertyCard.coordinate, offset: offset)

        addSubview(cardView)
        cardView.frame = bounds

        // Setup tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tapGesture)
        isUserInteractionEnabled = true
    }

    @objc private func handleTap() {
        // Handle tap
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
```

## Previews

The component includes multiple SwiftUI previews:

- **Default Annotation** - Basic examples with different sizes
- **With Numeric Values** - Shows automatic formatting
- **Various Widths** - Width range demonstration
- **On Map Background** - Simulates map appearance

To view previews in Xcode:
1. Open the DesignSystem package
2. Navigate to `PropertyAnnotationCard.swift`
3. Enable Canvas (⌥⌘↩)
4. Select a preview from the dropdown

## Migration from Old Implementation

If you're migrating from the existing `PropertyAnnotationView.swift`:

### Before
```swift
// UIKit-based, custom drawing
class PropertyAnnotationView: MTCustomAnnotationView {
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let shapeLayer = CAShapeLayer()
    // ... complex shape drawing code
}
```

### After
```swift
// Reusable DesignSystem component
let annotationView = PropertyAnnotationCardView(
    title: property.specs,
    rentalReturnPercent: property.rentalYield,
    priceGrowthPercent: property.capitalGrowth,
    width: 160
)
```

## Benefits

✅ **Pixel-perfect** - Matches Figma design exactly
✅ **Reusable** - Can be used across the app, not just maps
✅ **SwiftUI-first** - Modern, declarative approach
✅ **UIKit compatible** - Wrapper provided for UIKit integration
✅ **Type-safe** - Uses DesignSystem colors and fonts
✅ **Testable** - Easy to preview and test in isolation
✅ **Maintainable** - Single source of truth in DesignSystem

## Notes

- All fonts are from the DesignSystem Blinker font family
- All colors use DesignSystem color palette
- No hardcoded hex values or magic numbers
- SwiftUI component is platform-independent (works on iOS, macOS with SwiftUI)
- UIKit wrapper specifically for iOS map integration
