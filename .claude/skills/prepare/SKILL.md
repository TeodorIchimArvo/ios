---
name: prepare
description: Researches the codebase before implementation. Finds reusable DesignSystem components, Networking models, services, and integration points for a given topic. Use when planning implementation or when the user asks about how something works in the codebase.
argument-hint: <topic>
---

## Prerequisite
- A recent research run is required for all implementation skills.
- If you have not performed research for the current topic, run this skill first.

## Workflow

1. **Research Phase**: Perform deep searches in specified locations.
2. **Report Generation**: Compile the research findings into the report format below.
3. **Context Snapshot**: Generate the `Context Snapshot` as the final part of the report.

## Search locations

1. `DesignSystem/Sources/DesignSystem/Components/` — reusable UI components
2. `Networking/Sources/Networking/` — services and API models
3. `Arvo/Arvo/` — feature directories for similar patterns
4. `Arvo/Arvo/Helpers/` and `Arvo/Arvo/Extensions/` — shared utilities
5. `Arvo/Arvo/Configuration/` — feature flags, MapTiler config
6. `Arvo/Arvo/Navigation/NavigationPaths.swift` — navigation enum cases

## What to look for

- Existing components/models that can be reused as-is
- Protocols that define contracts (grep for `protocol.*Protocol`)
- Service methods in `PropertiesService`, `AuthService`, `DatabaseService`, `EdgeFunctionsService`
- Manager singletons (`CartManager`, `OnboardingManager`, `VerificationBannerManager`)
- Localization keys in `SupportingFiles/en.lproj/Localizable.strings`

## Report format

### Reusable Code Found
List components, services, models with file paths.

### Patterns to Follow
Specific patterns from similar features with `file:line` references.

### New Code Needed
What must be created (views, viewmodels, models, service methods).

### File Placement
Exact directories for new files per project conventions.

### Recommended Approach
Implementation sequence with dependencies between pieces.

### Context Snapshot (For Implementation)
Provide a concise, structured markdown block that contains:
- **Models**: List of required model types and their properties.
- **Services**: Required service methods/protocols.
- **UI Components**: List of existing components to be used.
- **Navigation**: Specific `NavigationPath` cases to be added or used.
- **Localization**: List of required localization keys.

**This snapshot should be designed so that it can be copy-pasted directly into an implementation tool (e.g., `/new-feature`) to provide all necessary context without further research.**
