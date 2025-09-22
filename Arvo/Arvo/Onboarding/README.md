# Onboarding System

A comprehensive, generic onboarding flow system for the Arvo iOS app that supports both sign-up and log-in flows with smooth animations between steps.

## Features

- **Generic Design**: Supports both sign-up and log-in flows
- **Smooth Animations**: Card-based transitions between steps
- **Customizable Steps**: Easy to add, remove, or reorder steps
- **Design System Integration**: Uses existing DesignSystem SPM components
- **State Management**: Comprehensive data models and validation
- **Flexible Configuration**: Customizable flow behavior

## Architecture

### Core Components

1. **OnboardingModels.swift**: Data models, enums, and configuration
2. **OnboardingView.swift**: Main container view with animations
3. **OnboardingViewModel.swift**: Business logic and state management
4. **OnboardingManager.swift**: Singleton for app-wide onboarding management
5. **Steps/**: Individual step components

### Flow Types

- **Sign Up Flow**: Complete user registration process
- **Log In Flow**: Simplified authentication process

## Usage

### Basic Integration

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        YourMainView()
            .onboardingOverlay()
    }
}
```

### Starting Onboarding

```swift
// Start sign-up flow
OnboardingManager.shared.startOnboarding(flow: .signUp)

// Start log-in flow
OnboardingManager.shared.startOnboarding(flow: .logIn)
```

### Custom Configuration

```swift
let customSteps: [OnboardingStep] = [
    .welcome,
    .signIn,
    .confirmCode,
    .loading
]

let config = OnboardingManager.shared.getCustomConfiguration(
    for: .logIn,
    steps: customSteps,
    allowBackNavigation: true,
    allowSkipSteps: true,
    autoAdvanceOnCompletion: true
)
```

## Available Steps

### Authentication Steps

- `welcome`: Welcome screen with app introduction
- `signIn`: Email/password sign-in form
- `signUp`: Email/password sign-up form with validation
- `confirmCode`: 6-digit verification code input

### Account Creation Steps

- `createAccount`: Personal information form
- `employmentStatus`: Employment status selection
- `employmentDetails`: Employer information
- `employerAddress`: Address confirmation
- `workDetails`: Industry and job title
- `wealthSource`: Source of funds selection
- `investmentAmount`: Investment amount with slider

### Verification Steps

- `verifyAccount`: Address verification
- `verifyIdentity`: Identity verification
- `notifications`: Notification permissions
- `loading`: Loading/setup screen
- `verified`: Success confirmation

## Data Models

### OnboardingUserData

Contains all user input data:

- Personal information (name, email, phone, etc.)
- Employment details
- Financial information
- Verification status
- Preferences

### OnboardingConfiguration

Controls flow behavior:

- Flow type (sign-up/log-in)
- Step sequence
- Navigation options
- Auto-advance settings

## Customization

### Adding New Steps

1. Add new case to `OnboardingStep` enum
2. Implement step view component
3. Add step to default configurations
4. Update validation logic in ViewModel

### Modifying Existing Steps

1. Edit the corresponding step view file
2. Update validation in `OnboardingViewModel.validateCurrentStep()`
3. Modify data models if needed

### Styling

The system uses DesignSystem SPM components:

- `PrimaryButton` for actions
- `TextInput` for text fields
- `PhoneNumberInput` for phone numbers
- `VerificationCodeInput` for codes
- `PopupContainer` for modals

### Icons

Icons are exposed through the DesignSystem module:

```swift
// Using static properties
Image.chartIcon
Image.plantFill
Image.twoCoins
Image.bell
Image.sparkles

// Using convenience initializer
Image(designSystem: "chart-icon")
```

Available icons:

- `chartIcon`, `plantFill`, `twoCoins`
- `bell`, `sparkles`, `close`, `moreVertical`
- `shareIcon`, `shoppingCart`, `star`
- `timelineCheckmark`, `x`, `mingcuteBalance`
- Tab icons: `awardTab`, `chartTab`, `homeTab`, `userTab`, `walletTab`
- Property icons: `propertyPreview1`, `propertyPreview2`, `propertyPreview3`
- Step card icons: `stepCardAgreement`, `stepCardCalendar`, etc.
- Logo: `arvoLogo`
- Loader frames: `loader1`, `loader3`, `loader5`, `loader9`

### Animated Loader

The system includes a smooth animated loader component:

```swift
AnimatedLoader(
    frameDuration: 0.15,  // Time between frames
    size: 40,             // Size of the loader
    color: .primaryOrange // Color of the loader
)
```

The loader animates through the sequence: loader-1 → loader-3 → loader-5 → loader-9 → loader-5 → loader-3 → loader-1, creating a smooth pulsing effect.

## State Management

### OnboardingManager

- Singleton pattern for app-wide access
- Manages presentation state
- Handles completion tracking
- Provides configuration helpers

### OnboardingViewModel

- Manages step navigation
- Handles user data
- Validates inputs
- Processes actions

## Animation System

- **Card Transitions**: Smooth horizontal sliding between steps
- **Scale Effects**: Subtle button press animations
- **Progress Indicators**: Visual step progress
- **Loading States**: Animated loading screens

## Integration Points

### App Integration

```swift
// In your main app file
TabsHolderView()
    .onboardingOverlay()
```

### Navigation Integration

The system automatically handles:

- Step progression
- Back navigation
- Skip functionality
- Completion flow

## Error Handling

- Input validation with user feedback
- Network error handling
- Graceful fallbacks
- User-friendly error messages

## Testing

Use `OnboardingExampleView` for testing:

- Different flow types
- Custom configurations
- State management
- UI interactions

## Future Enhancements

- A/B testing support
- Analytics integration
- Dynamic step ordering
- Multi-language support
- Accessibility improvements
