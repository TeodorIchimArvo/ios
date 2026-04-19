# CurrencyText Component

A SwiftUI component that displays currency amounts with the Dirham sign (د.إ) icon, automatically aligning the icon size with the text font.

## Features

- ✅ Automatic icon sizing based on font size
- ✅ Support for different Blinker font weights (Light, Regular, SemiBold, Bold)
- ✅ Flexible icon positioning (leading or trailing)
- ✅ Automatic number formatting with thousand separators
- ✅ Support for Double, Int, and String values
- ✅ Customizable spacing between icon and text
- ✅ Full color customization

## Basic Usage

### Convenience Methods (Recommended)

The easiest way to use `CurrencyText` is through the convenience methods:

```swift
import DesignSystem

// Bold currency text
CurrencyText.bold(value: 3000, size: 32, color: .darkGray)

// Semi-bold currency text
CurrencyText.semiBold(value: 1500.50, size: 24, color: .primaryOrange)

// Regular currency text
CurrencyText.regular(value: 250, size: 16, color: .gray)

// Light currency text
CurrencyText.light(value: 99, size: 14, color: .secondaryGray)
```

### Full Initializer

For more control, use the full initializer:

```swift
CurrencyText(
    value: 3000,
    font: .blinkerBold(size: 32),
    fontSize: 32,
    color: .darkGray,
    iconPosition: .leading,
    spacing: 2
)
```

## Parameters

### Convenience Methods

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `value` | `Double` | - | The currency value to display |
| `size` | `CGFloat` | - | Font size in points |
| `color` | `Color?` | `nil` | Text color (uses primary color if nil) |
| `iconPosition` | `IconPosition` | `.leading` | Position of dirham icon |

### Full Initializer

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `value` | `Double`/`Int`/`String` | - | The value to display |
| `font` | `Font` | - | SwiftUI font to use |
| `fontSize` | `CGFloat` | - | Font size (for icon calculation) |
| `color` | `Color?` | `nil` | Text color |
| `iconPosition` | `IconPosition` | `.leading` | Icon position (.leading or .trailing) |
| `spacing` | `CGFloat` | `2` | Space between icon and text |

## Examples

### Property Price Display

```swift
VStack(alignment: .leading, spacing: 8) {
    Text("Property Price")
        .font(.blinkerSemiBold(size: 16))
        .foregroundStyle(Color.gray)

    CurrencyText.bold(value: 1250000, size: 32, color: .darkGray)
}
```

### Investment Metrics

```swift
HStack {
    Text("Average Investment:")
        .font(.blinker(size: 14))
        .foregroundStyle(Color.gray)

    Spacer()

    CurrencyText.semiBold(value: 50000, size: 14, color: .darkGray)
}
```

### Returns Display

```swift
HStack {
    Text("Expected Return:")
        .font(.blinker(size: 14))
        .foregroundStyle(Color.gray)

    Spacer()

    CurrencyText.semiBold(value: 7500, size: 14, color: .secondaryGreen4)
}
```

### Trailing Icon Position

```swift
CurrencyText.bold(
    value: 5000,
    size: 20,
    iconPosition: .trailing
)
```

### Custom Spacing

```swift
// No spacing
CurrencyText.regular(value: 2000, size: 16, spacing: 0)

// More spacing
CurrencyText.regular(value: 2000, size: 16, spacing: 8)
```

### With Different Value Types

```swift
// Double (with decimals)
CurrencyText.regular(value: 1500.50, size: 16)

// Integer
CurrencyText.regular(value: 3000, size: 16)

// String (custom formatted)
CurrencyText(
    value: "3,000.00",
    font: .blinker(size: 16),
    fontSize: 16
)
```

## Automatic Number Formatting

The component automatically formats numbers with:
- Thousand separators (1,250,000)
- Decimal places only when needed (1500 vs 1500.50)
- Maximum 2 decimal places

## Icon Sizing

The dirham icon is automatically sized to 85% of the font size for optimal visual alignment with the text baseline.

| Font Size | Icon Size |
|-----------|-----------|
| 32pt | 27.2pt |
| 24pt | 20.4pt |
| 16pt | 13.6pt |
| 14pt | 11.9pt |

## Integration with Existing Code

Replace existing currency displays:

### Before
```swift
Text("AED \(viewModel.property?.formattedPrice ?? "")")
    .font(.blinkerBold(size: 32))
    .foregroundStyle(Color.darkGray)
```

### After
```swift
CurrencyText.bold(
    value: viewModel.property?.price ?? 0,
    size: 32,
    color: .darkGray
)
```

## Best Practices

1. **Use convenience methods** for standard Blinker fonts
2. **Match color with surrounding text** for consistency
3. **Use appropriate font weights**:
   - Bold (24pt+) for main prices
   - SemiBold (14-20pt) for metrics
   - Regular/Light for secondary information
4. **Keep icon position consistent** within the same section
5. **Use default spacing (2pt)** for most cases

## Notes

- The component is part of the DesignSystem package
- Requires the Blinker font family to be installed
- The dirham icon asset must be available in the design system
- Color defaults to `Color.primary` if not specified
