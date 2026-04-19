---
name: release
description: Prepares an iOS release with version bump, changelog generation, pre-release checklist, git tagging, and distribution guidance.
argument-hint: <version>
disable-model-invocation: true
---

Prepare an iOS release for: $ARGUMENTS

## Steps

### 1. Read current state
- Version from Info.plist (`CFBundleShortVersionString`, `CFBundleVersion`)
- Git history since last release tag
- Current branch state

### 2. Determine version
- **MAJOR** (X.0.0): Breaking changes
- **MINOR** (0.X.0): New features
- **PATCH** (0.0.X): Bug fixes

### 3. Generate changelog
From git history since last tag:
```
## [version] - YYYY-MM-DD
### Added / Changed / Fixed / Removed
```

### 4. Pre-release checklist

**Code:** No force-unwraps, no debug logging, no TODO/FIXME for this release.

**Build:** Release configuration succeeds, no warnings, packages resolve.

**Localization:** All strings in 6 languages (en, ar, de, es, pl, uk), RTL correct for Arabic.

**UI:** Dark mode, Dynamic Type, all device sizes, launch screen.

**Config:** `SupabaseConfig.plist` → production, `FeatureFlags.swift` correct, MapTiler production key, Google Sign-In production.

**Legal:** Privacy labels current, terms up to date.

### 5. Version bump
1. `Info.plist` → `CFBundleShortVersionString` = new version
2. `Info.plist` → `CFBundleVersion` = new build number

### 6. Git tag
```bash
git tag -a v{version} -m "Release v{version}: brief description"
```

### 7. Distribution
TestFlight (internal) → TestFlight (external) → App Store submission.

## Output
1. Current vs proposed version
2. Generated changelog
3. Checklist status (pass/fail)
4. Commands to execute

Do not execute version changes without user confirmation.
