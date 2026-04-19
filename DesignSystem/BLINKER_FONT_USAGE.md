# Blinker Font Usage Guide

The Blinker font family has been integrated into the DesignSystem package and is ready to use throughout the Arvo app.

## Font Weights Available

- **Light** - Blinker-Light.ttf
- **Regular** - Blinker-Regular.ttf
- **SemiBold** - Blinker-SemiBold.ttf
- **Bold** - Blinker-Bold.ttf

## Setup

The fonts are automatically registered when the app launches via `FontRegistration.registerFonts()` in `ArvoApp.swift`.

## SwiftUI Usage

### Using Font Extension Methods

```swift
import SwiftUI
import DesignSystem

// Regular weight
Text("Hello World")
    .font(.blinker(size: 16))

// Light weight
Text("Subtitle text")
    .font(.blinkerLight(size: 14))

// Semi-bold weight
Text("Important text")
    .font(.blinkerSemiBold(size: 18))

// Bold weight
Text("Header text")
    .font(.blinkerBold(size: 24))
```

### Common Use Cases

```swift
// Body text
Text("Lorem ipsum dolor sit amet")
    .font(.blinker(size: 16))

// Headers
Text("Section Title")
    .font(.blinkerBold(size: 20))

// Captions
Text("Additional info")
    .font(.blinkerLight(size: 12))

// Button labels
Button("Continue") {
    // action
}
.font(.blinkerSemiBold(size: 16))
```

## UIKit Usage

For UIKit components, you can use the UIFont extension:

```swift
import UIKit
import DesignSystem

let label = UILabel()
label.font = .blinker(size: 16)

// Or with different weights
label.font = .blinkerBold(size: 20)
label.font = .blinkerLight(size: 14)
label.font = .blinkerSemiBold(size: 18)
```

## Font Specifications

| Weight | Font Name | File |
|--------|-----------|------|
| Light | Blinker-Light | Blinker-Light.ttf |
| Regular | Blinker-Regular | Blinker-Regular.ttf |
| SemiBold | Blinker-SemiBold | Blinker-SemiBold.ttf |
| Bold | Blinker-Bold | Blinker-Bold.ttf |

## Fallback Behavior

If a font fails to load (should never happen in production), the extensions will fallback to the system font:
- SwiftUI: `.custom()` will use system font
- UIKit: `.systemFont()` with appropriate weight

## Troubleshooting

If fonts don't appear correctly:

1. Verify `FontRegistration.registerFonts()` is called in `ArvoApp.init()`
2. Check console logs for font registration success messages
3. Clean build folder (Cmd+Shift+K) and rebuild
4. Verify font files exist in `DesignSystem/Sources/DesignSystem/Resources/Fonts/`

## Example Component

```swift
struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Welcome to Arvo")
                .font(.blinkerBold(size: 32))
                .foregroundColor(.darkGray)

            Text("Invest in premium real estate")
                .font(.blinker(size: 18))
                .foregroundColor(.gray)

            Text("Get started today")
                .font(.blinkerLight(size: 14))
                .foregroundColor(.secondaryGray)
        }
    }
}
```

## Notes

- Font files are located in `DesignSystem/Sources/DesignSystem/Resources/Fonts/`
- Fonts are registered automatically on app launch
- All font methods are public and available throughout the app
- The font family is "Blinker" from Google Fonts
