---
name: new-component
description: Creates a new DesignSystem component with public API, design tokens, documentation, and SwiftUI preview.
argument-hint: <component-name>
disable-model-invocation: true
---

## Prerequisite
- You MUST run `/prepare <component-name>` before executing this skill.
- Ensure you have a valid **Context Snapshot** from the research phase to guide implementation.

Create a new DesignSystem component for: $ARGUMENTS

## Pre-creation research

1. Search `DesignSystem/Sources/DesignSystem/Components/` for existing components that might already solve this need
2. Check if a similar component can be extended instead
3. Review design tokens: `Color+DesignSystem.swift`, `Font+DesignSystem.swift`, `Image+DesignSystem.swift`

## File placement

Simple component (single file):

```
DesignSystem/Sources/DesignSystem/Components/{ComponentName}.swift
```

Complex component (multiple files):

```
DesignSystem/Sources/DesignSystem/Components/{ComponentName}/
├── {ComponentName}.swift
├── {ComponentName}Style.swift  (if needed)
└── {ComponentName}Model.swift  (if needed)
```

## Template

For the Swift code template, see [template.md](template.md).

## Conventions

- All types and initializers must be `public`
- Use Blinker font family via `Font+DesignSystem.swift`
- Use design system color tokens from `Color+DesignSystem.swift`
- Support light and dark mode
- Keep components stateless — data in, actions out
- Use `ViewBuilder` for customizable content slots
- Include `#Preview`

## Validation
- [ ] Run `/review-code <file_path>` on the new component to ensure it adheres to `CLAUDE.md` and `Object Calisthenics`.
- [ ] Verify that the component uses existing design tokens (colors, fonts) instead of hardcoded values.
- [ ] Ensure the component is tested for both Light and Dark modes.

