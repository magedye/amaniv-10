# AMANI App Data Quality Final Report

- Source file: `D:\AMANIV10\amani-app.json`
- Clean file: `D:\AMANIV10\amani-app-clean.json`

## Summary
- Controls: `144`
- Duplicate candidate controls: `24`
- Duplicate groups: `7`
- Fixed issues: `465`
- Human review needed: `0`

## Fixed Issues
- domain_normalized_for_filtering: `144`
- family_normalized_for_filtering: `144`
- tags_deduplicated_or_normalized: `98`
- threats_canonicalized: `49`
- duplicate_metadata_added: `24`
- audit_steps_simplified: `5`
- fix_steps_simplified: `1`

## Duplicate Groups
- `DUP-01`: `DAT-05, DEV-15`
- `DUP-02`: `DEV-13, MOB-20`
- `DUP-03`: `APP-07, MBR-01`
- `DUP-04`: `DEV-04, HUM-06, MOB-18`
- `DUP-05`: `COM-10, DEV-11, IAM-15`
- `DUP-06`: `DEV-16, MOB-02, MOB-04, MOB-05, MOB-14, PHY-03`
- `DUP-07`: `DEV-09, PRIV-03, PRIV-04, PRIV-05, PRIV-06, PRIV-07`

## Human Review Items
- None

## Integrity Checks
- Unique IDs: `True`
- Parent references valid: `True`
- Circular references: `0`
- Parent-child links: `60`
- JSON validation errors: `0`

## Distribution
- control_level: `{'technical': 124, 'strategic': 8, 'behavioral': 12}`
- priority: `{'critical': 36, 'high': 67, 'medium': 39, 'low': 2}`

## Notes
- The model remains user-focused and does not add impact, likelihood, asset value, adjusted score, or GRC-only fields.
- `risk_score` values were preserved except for type/range enforcement; no scoring redesign was applied.
- `quick_win` is calculated as `effort == low && risk_score >= 40`.
