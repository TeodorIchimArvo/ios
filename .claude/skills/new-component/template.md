# Component Template

```swift
import SwiftUI

/// Brief description of the component's purpose.
///
/// Usage:
/// ```swift
/// ComponentName(title: "Example", action: { })
/// ```
public struct {ComponentName}: View {

    // MARK: - Properties

    private let title: String

    // MARK: - Initialization

    /// Creates a new {ComponentName}.
    /// - Parameter title: Description
    public init(title: String) {
        self.title = title
    }

    // MARK: - Body

    public var body: some View {
        // Use design tokens:
        // Colors: Color.dsColorName
        // Fonts: .font(.blinkerRegular(size:))
        // Images: Image.dsImageName
    }
}

// MARK: - Preview

#Preview {
    {ComponentName}(title: "Preview")
}
```
