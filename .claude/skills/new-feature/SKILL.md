---
name: new-feature
description: Scaffolds a new feature with MVVM structure including View, ViewModel, Protocol, navigation integration, and localization stubs.
argument-hint: <feature-name>
disable-model-invocation: true
---

## Prerequisite
- You MUST run `/prepare <feature-name>` before executing this skill.
- Ensure you have a valid **Context Snapshot** from the research phase to guide implementation.

Scaffold a new feature for: $ARGUMENTS

## Pre-scaffold research

1. Search existing features in `Arvo/Arvo/` for the closest pattern
2. Check DesignSystem for UI components this feature needs
3. Check Networking for relevant models/service methods
4. Check `NavigationPaths.swift` for navigation integration

## Directory structure

Create under `Arvo/Arvo/{FeatureName}/`:

```
{FeatureName}/
├── {FeatureName}View.swift
├── {FeatureName}ViewModel.swift
├── {FeatureName}ViewModelProtocol.swift
└── Models/  (if needed)
```

## Templates

For Swift code templates, see [templates.md](templates.md).

## Integration steps

1. Add navigation case to appropriate enum in `NavigationPaths.swift`
2. Add `.navigationDestination` handler in parent view
3. Add localization keys to all 6 `.lproj/Localizable.strings` files
4. Reuse DesignSystem components — do not create custom UI

## Checklist

- [ ] Feature directory created under `Arvo/Arvo/`
- [ ] ViewModel protocol defined
- [ ] ViewModel: `@MainActor`, `@Published`, `async/await`
- [ ] View uses generic ViewModel protocol type
- [ ] Navigation case added to `NavigationPaths.swift`
- [ ] DesignSystem components reused
- [ ] Localization keys added to all 6 language files
- [ ] No force-unwraps, `[weak self]` in closures

## Validation
- [ ] Run `/review-code <file_path>` on all newly created files to ensure compliance with `CLAUDE.md` standards.
- [ ] Verify that all new localization keys are present in all 6 language files.

Generate real implementations, not TODO placeholders.
