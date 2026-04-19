---
name: review-code
description: Reviews a Swift file against project standards. Checks architecture, memory management, Object Calisthenics, DesignSystem reuse, and naming. Reports issues grouped by severity with fix suggestions.
argument-hint: <file-path>
---

Review the following file against project standards: $ARGUMENTS

Read the file first, then evaluate against each category.

For the detailed checklist, see [checklist.md](checklist.md).

## Severity levels

**CRITICAL** — Must fix. Bugs, crashes, memory leaks, force-unwraps, retain cycles.

**WARNING** — Should fix. Pattern violations, missing component reuse, organization issues, Object Calisthenics violations (new code only).

**SUGGESTION** — Nice to have. Documentation, naming polish, style consistency.

## Output format

For each issue:
- Line number and code snippet
- What's wrong
- Corrected code

End with: `X critical / Y warnings / Z suggestions`
