---
name: localize
description: Adds or updates localization strings across all 6 language files (en, ar, de, es, pl, uk). Audits for missing translations and hardcoded strings.
argument-hint: <feature or strings>
disable-model-invocation: true
---

Manage localization for: $ARGUMENTS

## File locations

All 6 files must be updated together:
```
Arvo/Arvo/SupportingFiles/en.lproj/Localizable.strings
Arvo/Arvo/SupportingFiles/ar.lproj/Localizable.strings
Arvo/Arvo/SupportingFiles/de.lproj/Localizable.strings
Arvo/Arvo/SupportingFiles/es.lproj/Localizable.strings
Arvo/Arvo/SupportingFiles/pl.lproj/Localizable.strings
Arvo/Arvo/SupportingFiles/uk.lproj/Localizable.strings
```

## Key naming convention

Snake_case with feature prefix:
```
"{feature}_{element}_{description}" = "English text";
```

Examples:
```
"wallet_title" = "Wallet";
"wallet_button_deposit" = "Deposit Funds";
"property_detail_section_highlights" = "Highlights";
```

## Operations

**Add new strings:**
1. Define keys and English values
2. Add to ALL 6 files
3. For non-English: use English as placeholder with `// TODO: translate` comment
4. Group with existing keys for the same feature

**Update strings:**
1. Find key in all 6 files
2. Update values
3. If meaning changed, mark non-English for re-translation

**Audit:**
1. Compare keys across all 6 files
2. Report missing keys
3. Find hardcoded strings in code that should be localized

## String formatting
```
"wallet_balance_amount" = "Balance: %@";
"property_investors_count" = "%d investors";
```

## Output
1. String keys being added/modified
2. Exact additions for each of the 6 files
3. Hardcoded strings found that should be localized
4. Code changes to reference new keys

Never add a key to only some files.
