---
name: debug
description: Investigates bugs with structured hypothesis testing. Traces data flow through View, ViewModel, Service, and Supabase layers. Checks project-specific pitfalls including concurrency, state management, navigation, and networking. Use when the user reports a bug or unexpected behavior.
argument-hint: <issue-description>
---

Investigate and debug: $ARGUMENTS

## Protocol

### 1. Understand the problem
- Expected behavior vs actual behavior
- When did it start? (recent change? always broken?)
- Consistent or intermittent?

### 2. Gather evidence
- Trace the data flow: View → ViewModel → Service → Supabase
- Read affected files completely
- Check recent git changes: `git log --oneline -10 -- {file}`
- Search for related code calling the same service/method

### 3. Form hypotheses
Rank by likelihood:
```
H1 (most likely): [description] — because [evidence]
H2: [description] — because [evidence]
H3: [description] — because [evidence]
```

### 4. Test hypotheses
For each, starting with most likely: identify the specific code, read it, check if hypothesis holds.

### 5. Check project-specific pitfalls
See [common-issues.md](common-issues.md) for Arvo-specific patterns that commonly cause bugs.

### 6. Propose fix
1. Explain root cause
2. Show minimal fix
3. Explain why it's correct
4. Identify side effects
5. Confirm before applying

## Rules
- Do not apply speculative fixes
- Fix root cause, not symptom
- One fix at a time — verify before additional changes
- If pattern is used elsewhere, check other instances
