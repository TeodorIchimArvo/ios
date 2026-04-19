---
name: fix-ui
description: Fixes UI discrepancies between the current SwiftUI implementation and a Figma design. Compares screenshot to code, identifies mismatches in spacing, typography, colors, layout, and components, then applies corrections.
argument-hint: <figma-url> <file-path> [issue description]
disable-model-invocation: true
---

Fix UI implementation to match Figma design.

Input: $ARGUMENTS

## Workflow

### 1. Capture both sides

**Figma design:**
- Use `get_screenshot` to capture the target design
- Use `get_design_context` to extract spacing, colors, fonts, and layout details

**Current implementation:**
- Read the SwiftUI file specified
- Identify all DesignSystem components, hardcoded values, and layout modifiers used

### 2. Compare systematically

Check each category for mismatches:

**Spacing & Layout:**
- Padding values (top, bottom, leading, trailing)
- Spacing in VStack/HStack
- Frame sizes and alignment
- Section gaps and dividers

**Typography:**
- Font family (should be Blinker via `Font+DesignSystem.swift`)
- Font size and weight
- Line height / line spacing
- Text color

**Colors:**
- Background colors (use `Color+DesignSystem.swift` tokens, not hex)
- Text colors
- Border / divider colors
- Opacity values

**Components:**
- Correct DesignSystem component used (check [component-map](../figma-to-code/component-map.md))
- Component configuration (size, style, variant)
- Missing or extra UI elements

**Layout structure:**
- Correct nesting (VStack vs HStack vs ZStack)
- Scroll behavior
- Conditional visibility
- Safe area handling

### 3. Apply fixes

For each mismatch:
1. State what's wrong (current vs expected)
2. Apply the minimal fix
3. Use DesignSystem tokens — never hardcode colors/fonts

### 4. Verify

After fixes, summarize:
```
Fixed N issues:
- [category]: description of fix
- [category]: description of fix
```

## Rules

- Prefer DesignSystem tokens over raw values
- Do not restructure code beyond what's needed to fix the UI
- Do not change ViewModel logic or data bindings
- If the design requires a component that doesn't exist in DesignSystem, flag it — don't create inline custom UI
- If the user described specific issues, prioritize those first
