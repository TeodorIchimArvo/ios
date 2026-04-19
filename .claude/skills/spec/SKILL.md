---
name: spec
description: Generates a specification with atomic requirements, acceptance criteria, architecture mapping, localization needs, and test plan. Use when defining requirements before implementation.
argument-hint: <feature>
disable-model-invocation: true
---

Create a specification for: $ARGUMENTS

## Pre-spec research

1. Search for existing implementations related to this feature
2. Identify reusable DesignSystem components, Networking models/services
3. Check `NavigationPaths.swift` for navigation integration
4. Check `SupportingFiles/en.lproj/Localizable.strings` for existing keys

## Specification structure

### Title and Description
Clear title. 2-3 sentences on purpose and user value.

### Requirements
Numbered. Each must be atomic (no compound "and"), specific, and testable.

Format: `R1: [Category] Description`

Categories: `[UI]`, `[Logic]`, `[Data]`, `[Navigation]`, `[Localization]`, `[Error]`, `[Performance]`

### Acceptance Criteria
Per requirement: **Given** (precondition) → **When** (action) → **Then** (outcome).

### Architecture
- Owning module (Arvo / DesignSystem / Networking)
- Pattern (MVVM + Service Layer / Clean Architecture)
- Data flow: View → ViewModel → Service → Supabase

### Affected Files

| Action | File Path | Change |
|--------|-----------|--------|
| Create | ... | ... |
| Modify | ... | ... |
| Reuse  | ... | ... |

### Localization
User-facing strings with proposed keys. Must be added to all 6 language files (en, ar, de, es, pl, uk).

### Test Plan

| Requirement | Test Method | Type |
|-------------|------------|------|
| R1 | `test_feature_scenario_expected` | Unit |

### Out of Scope
What this spec does NOT cover.
