---
name: create-test
description: Generates XCTest files with AAA pattern, protocol-based mocking, async testing, and project coverage targets.
argument-hint: <file-or-feature>
disable-model-invocation: true
---

Generate tests for: $ARGUMENTS

## Steps

1. Read the source file to understand all public methods and behaviors
2. Identify the protocol it conforms to (find the Protocol file)
3. Identify dependencies that need mocking (services, managers)
4. Generate the test file

## File placement

| Module | Test Location |
|--------|--------------|
| DesignSystem | `DesignSystem/Tests/DesignSystemTests/` |
| Networking | `Networking/Tests/NetworkingTests/` |
| Arvo | `Arvo/ArvoTests/` |

## Standards

For naming conventions, test structure, mock patterns, and examples, see [patterns.md](patterns.md).

## What to test

**ViewModels:** Initial state, each public method's effect on `@Published` properties, error handling, loading state transitions.

**Services:** Request formation, response parsing, error mapping.

**Models:** Codable roundtrip, computed properties, Equatable/Hashable.

## Coverage targets

| Layer | Target |
|-------|--------|
| Domain | 100% |
| Application | 100% |
| Interface Adapters | 90%+ |
| Infrastructure | Critical paths |

Generate complete test files with real assertions, not placeholders.
