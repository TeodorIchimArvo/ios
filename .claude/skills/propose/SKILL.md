---
name: propose
description: Provides a solution outline without modifying code. Returns problem statement, architecture validation, pseudocode, risk assessment, and affected files. Use when the user wants to evaluate an approach before implementing.
argument-hint: <feature or change>
disable-model-invocation: true
---

Provide guidance only — do not implement or modify code.

For: $ARGUMENTS

## Steps

1. Read related source files in the affected feature area
2. Check DesignSystem for existing components
3. Check Networking for existing service methods and models
4. Review `NavigationPaths.swift` if navigation changes are involved

## Proposal structure

### Problem Statement
Current behavior or gap. Who is affected.

### Proposed Solution
Approach, intended effect, which pattern applies (MVVM + Service Layer for existing, Clean Architecture for new).

### Architecture Validation
- Dependency direction correct? (outer depends on inner)
- Constructor injection or `.shared` singleton?
- Follows MVVM + Service Layer + Manager pattern?

### Pseudocode
Key logic in Swift. Include type signatures, protocol conformances. Mark which module each piece belongs to (Arvo / DesignSystem / Networking).

### Affected Files
- **Modified**: existing files with change descriptions
- **Created**: new files with target directories
- **Deleted**: files that become redundant

### Risk Assessment
- Breaking changes to existing functionality
- Impact on other features sharing modified code
- Localization requirements (6 languages)
- Performance considerations

Be terse in English, expressive in code. Include specific file paths, function names, and types.
