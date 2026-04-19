# MapPropertyDetailPopup

A SwiftUI component that displays detailed property information in a popup overlay, designed for map interactions in real estate applications.

## Overview

`MapPropertyDetailPopup` provides a clean, professional interface for displaying property details when users interact with property markers on a map. The component follows the project's DesignSystem patterns and includes comprehensive accessibility support.

## Features

- **Property Image Display**: Async image loading with loading states, error handling, and placeholder
- **Price Information**: Formatted currency display using the DesignSystem's CurrencyText component
- **Location Details**: Property title and address with map pin indicator
- **Specifications**: Property details (bedrooms, bathrooms, square footage) in a clean pill design
- **Investment Metrics**: Rental yield and price growth percentages
- **Action Buttons**: "View Details" and "Close" actions with proper accessibility labels
- **Accessibility**: Full VoiceOver support with proper labels, hints, and traits
- **Responsive Design**: Adapts to different content sizes and device orientations
- **Dark Mode**: Supports both light and dark appearance modes

## Architecture

The component follows Clean Architecture principles and Object Calisthenics by breaking down into small, focused subcomponents:

- **MapPropertyDetailPopup**: Main container coordinating all subcomponents
- **PropertyImageSection**: Image display with async loading and error states
- **PropertyInfoSection**: Title and address information
- **PropertySpecificationsSection**: Property specs in pill format
- **PropertyPriceSection**: Price display with currency formatting
- **PropertyMetricsSection**: Investment metrics display
- **PropertyActionSection**: Action buttons

## Usage

### Basic Usage

```swift
import DesignSystem

struct MapView: View {
    @State private var showPropertyDetails = false
    @State private var selectedProperty: MapPropertyDetailPopupModel?

    var body: some View {
        ZStack {
            // Your map view here
            MapView()

            if showPropertyDetails, let property = selectedProperty {
                MapPropertyDetailPopup(
                    model: property,
                    onViewDetails: {
                        // Navigate to full property details
                        navigateToPropertyDetails(property)
                    },
                    onClose: {
                        showPropertyDetails = false
                    }
                )
                .padding(20)
            }
        }
    }
}
```

### Creating a Model

```swift
let propertyModel = MapPropertyDetailPopupModel(
    title: "Luxury Apartment",
    address: "Downtown Dubai, Business Bay",
    specifications: "2 Bed | 3 Bath | 1,450 sqft",
    price: 1_250_000,
    rentalYield: "6.44%",
    priceGrowth: "+12%",
    imageURLStrings: [
        "https://example.com/property-image.jpg"
    ]
)
```

### With URL Objects

```swift
let imageURLs = [
    URL(string: "https://example.com/image1.jpg")!,
    URL(string: "https://example.com/image2.jpg")!
]

let propertyModel = MapPropertyDetailPopupModel(
    title: "Modern Villa",
    address: "Dubai Marina",
    specifications: "4 Bed | 5 Bath | 3,200 sqft",
    price: 4_500_000,
    rentalYield: "5.80%",
    priceGrowth: "+15%",
    imageURLs: imageURLs
)
```

### With Animation

```swift
struct MapView: View {
    @State private var showPopup = false

    var body: some View {
        ZStack {
            // Map content

            if showPopup {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showPopup = false
                    }

                VStack {
                    Spacer()

                    MapPropertyDetailPopup(
                        model: propertyModel,
                        onViewDetails: { /* ... */ },
                        onClose: { showPopup = false }
                    )
                    .padding(20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(response: 0.3), value: showPopup)
    }
}
```

## API Reference

### MapPropertyDetailPopup

```swift
public init(
    model: MapPropertyDetailPopupModel,
    onViewDetails: @escaping () -> Void = {},
    onClose: @escaping () -> Void = {}
)
```

**Parameters:**
- `model`: Property information to display
- `onViewDetails`: Closure called when "View Details" button is tapped
- `onClose`: Closure called when "Close" button is tapped

### MapPropertyDetailPopupModel

```swift
public init(
    title: String,
    address: String,
    specifications: String,
    price: Double,
    rentalYield: String,
    priceGrowth: String,
    imageURLs: [URL]
)
```

**Parameters:**
- `title`: Property name or description
- `address`: Full address or location description
- `specifications`: Property details (e.g., "2 Bed | 3 Bath | 1,450 sqft")
- `price`: Property price in currency units (e.g., 1250000)
- `rentalYield`: Rental yield percentage as string (e.g., "6.44%")
- `priceGrowth`: Price growth percentage as string (e.g., "+12%")
- `imageURLs`: Array of property image URLs

**Convenience Initializer:**

```swift
public init(
    title: String,
    address: String,
    specifications: String,
    price: Double,
    rentalYield: String,
    priceGrowth: String,
    imageURLStrings: [String]
)
```

## Design Specifications

### Layout
- Container padding: 16pt
- Corner radius: 16pt
- Element spacing: 16pt
- Shadow: radius 20pt, opacity 15%, y-offset 4pt

### Image
- Height: 200pt
- Corner radius: 12pt
- Aspect ratio: Fill
- Loading indicator: Primary orange color

### Typography
- Title: Blinker Bold, 20pt, Black
- Address: Blinker Regular, 14pt, Dark Gray
- Specifications: Blinker Regular, 14pt, Dark Gray
- Price label: Blinker Regular, 12pt, Dark Gray
- Price value: Blinker Bold, 24pt, Primary Orange
- Metric labels: Blinker Regular, 12pt, Dark Gray
- Metric values: Blinker Bold, 18pt, Black

### Colors
- Background: White
- Primary text: Black
- Secondary text: Dark Gray
- Accent: Primary Orange
- Specifications badge: Filter Light Gray

## Accessibility

The component includes comprehensive accessibility support:

- **VoiceOver Labels**: All elements have descriptive accessibility labels
- **Accessibility Hints**: Interactive elements include usage hints
- **Semantic Grouping**: Related information is grouped for better navigation
- **Header Traits**: Title is marked as a header
- **Button Traits**: Action buttons properly identified
- **Combined Elements**: Related text combined for cleaner navigation

### Testing Accessibility

1. Enable VoiceOver on your device
2. Navigate through the popup
3. Verify all elements are announced correctly
4. Test button actions with double-tap
5. Verify information is grouped logically

## Examples

### Mock Data

Use the provided mock data for testing and previews:

```swift
let mockProperty = MapPropertyDetailPopupModel.mock()
let mockWithImages = MapPropertyDetailPopupModel.mockWithMultipleImages()
```

### Preview Examples

The component includes several SwiftUI previews:

- **Default Property**: Basic usage with mock data
- **With Multiple Images**: Shows first image from array
- **Dark Mode**: Dark appearance support
- **Different Sizes**: Various property types and content lengths
- **On Map Background**: Simulated map context

## Integration with Existing Components

The component uses these DesignSystem components:

- **CurrencyText**: For formatted price display
- **PrimaryButton**: For action buttons
- **Color Extensions**: For consistent theming
- **Font Extensions**: For Blinker font family

## Best Practices

1. **Always provide onClose**: Even if using a custom dismiss mechanism
2. **Handle loading states**: Consider showing a loading indicator before displaying the popup
3. **Validate image URLs**: Ensure image URLs are valid to avoid broken image states
4. **Use animations**: Add transitions for smooth presentation and dismissal
5. **Test with long content**: Verify layout with long property names and addresses
6. **Test without images**: Handle cases where images might not be available
7. **Provide feedback**: Give users visual feedback on button interactions

## Performance Considerations

- Images are loaded asynchronously using `AsyncImage`
- Only the first image from the array is displayed
- Component uses efficient SwiftUI body calculations
- Minimal re-rendering through proper state management

## Future Enhancements

Potential improvements for future versions:

- [ ] Image carousel for multiple property images
- [ ] Favorite/save button
- [ ] Share functionality
- [ ] Map integration for "Directions" feature
- [ ] Similar properties suggestion
- [ ] Video thumbnail support
- [ ] 360° view integration

## Support

For issues, questions, or contributions, please refer to the main project documentation.

## Version History

- **1.0.0** (2025-11-09): Initial release
  - Basic property information display
  - Image loading with error states
  - Investment metrics
  - Action buttons
  - Full accessibility support

---

**Created**: 2025-11-09
**Author**: Farid Shabonov
**Component Family**: DesignSystem/Map Components
