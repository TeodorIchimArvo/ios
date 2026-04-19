---
name: figma-to-code
description: Converts Figma designs to SwiftUI code. Uses MCP tools to fetch design context, maps elements to existing DesignSystem components, and generates project-conformant code.
argument-hint: <figma-url>
disable-model-invocation: true
---

Convert a Figma design to SwiftUI code.

Input: $ARGUMENTS

## Workflow

### 1. Extract the design
- Parse fileKey and nodeId from the Figma URL
- Use `get_design_context` to fetch code and metadata
- Use `get_screenshot` for visual reference
- If no URL provided, ask for one

### 2. Inventory existing components
Before writing code, check what exists. See [component-map.md](component-map.md) for the full DesignSystem inventory.

### 3. Map design to code
For each element:
1. Match to existing DesignSystem component → use it
2. No match but reusable → create in DesignSystem
3. Feature-specific → create in feature directory

### 4. Generate SwiftUI
- Use DesignSystem components over custom implementations
- Use design tokens (Color+DesignSystem, Font+DesignSystem), not raw hex values
- Follow MVVM: View binds to ViewModel, no logic in View
- Add localization keys for all text
- Support dark mode via semantic colors

### 5. File organization
- Feature views → `Arvo/Arvo/{Feature}/`
- Reusable components → `DesignSystem/Sources/DesignSystem/Components/`
- New models → Networking or feature Models/

## Output
1. Component mapping table (Figma element → code component)
2. Generated SwiftUI code
3. New DesignSystem components needed
4. Localization keys to add
5. Assets needed (colors, images, icons)
