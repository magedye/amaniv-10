# AMANI Quality Review Report

- Source file: `D:\AMANIV10\amani-full.csv`
- Reviewed file: `D:\AMANIV10\amani-full-reviewed-v3.csv`
- Review date: `2026-04-28`

## Summary
- Row count: `144`
- Missing required fields after review: `0`
- Controls corrected/enriched: `144`
- duplicate_candidate count: `6`
- requires_review count: `10`

## Top 10 Issues Discovered
1. Missing required columns in source schema: `12`
2. Non-standard platform_environment values: `41`
3. Blank last_checked values in source; retained blank because no real assessment exists: `140`
4. Missing scoring/enrichment fields in source: `576`
5. Status values missing or invalid: `4`
6. Shifted metadata rows repaired: `4`
7. High effort/complexity values recalibrated: `8`
8. Potential duplicate controls marked for review: `6`
9. Missing or invalid automatable values: `4`
10. Invalid boolean values repaired: `4`

## Duplicate Candidates
- `DEV-13, MOB-20`: Avoid third-party keyboards / Avoid third-party keyboards
- `DEV-15, DAT-05`: Backup important data / Backup important data regularly
- `APP-07, MBR-01`: Block third-party cookies / Block third-party cookies

## Final Recommendations
- Keep `status` as `not_assessed` until controls are actually evaluated, then update `status_value` accordingly.
- Review the duplicate candidates manually; they were preserved and flagged instead of merged or deleted.
- Maintain scoring formulas whenever impact, likelihood, asset value, status, priority, or effort changes.
- Keep audit and remediation steps short, observable, and action-oriented.
- Add organization-specific framework IDs later if a formal compliance baseline is selected.
