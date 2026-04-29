# AMANI Architecture Report

- Source file: `D:\AMANIV10\amani-full-reviewed-v3.csv`
- Output file: `D:\AMANIV10\amani-full-v4.csv`
- Generated: `2026-04-28`
- Total controls: `144`

## Platform Structure Summary
- Control families: `23`
- Duplicate groups: `7`
- Parent controls with children: `18`

## Distribution By Control Level
- strategic: `8`
- technical: `124`
- behavioral: `12`

## Parent-Child Mappings
- `APP-06` -> `MBR-02, MBR-04`
- `APP-07` -> `MBR-01`
- `APP-14` -> `MBR-05, MBR-06`
- `COM-13` -> `COM-16, HUM-04`
- `DAT-05` -> `DEV-15, PRIV-02`
- `DAT-07` -> `DEV-01`
- `DEV-02` -> `MOB-15, MOB-19`
- `DEV-04` -> `HUM-06, MOB-18`
- `DEV-08` -> `MOB-10, MOB-11`
- `DEV-14` -> `APP-04, NET-04, MOB-01`
- `DEV-16` -> `PHY-03, MOB-02, MOB-03, MOB-04, MOB-05, MOB-09, MOB-14, PRIV-01`
- `HUM-01` -> `APP-01, COM-12, HUM-02, HUM-03`
- `HUM-05` -> `DEV-05, MOB-06`
- `IAM-01` -> `IAM-02, IAM-03, IAM-04, IAM-09, IAM-10, IAM-12, IAM-13, IAM-21, IAM-22`
- `IAM-05` -> `IAM-06, IAM-15, IAM-17, IAM-20, DEV-11, DAT-04`
- `IR-01` -> `IAM-07, DEV-12`
- `NET-02` -> `NET-03, NET-05, NET-06, NET-07, NET-10`
- `PHY-01` -> `IAM-08, IAM-19, DEV-21, PHY-02, PHY-06`

## Duplicate Groups
- `DUP-001-DATA-BACKUP`: `DAT-05, DEV-15`
- `DUP-002-THIRD-PARTY-KEYBOARDS`: `DEV-13, MOB-20`
- `DUP-003-THIRD-PARTY-COOKIES`: `APP-07, MBR-01`
- `DUP-004-APP-PERMISSIONS`: `DEV-04, HUM-06, MOB-18`
- `DUP-005-SMS-AVOIDANCE`: `COM-10, DEV-11, IAM-15`
- `DUP-006-SCREEN-LOCK`: `DEV-16, MOB-02, MOB-04, MOB-05, MOB-14, PHY-03`
- `DUP-007-PRIVACY-TRACKING`: `DEV-09, PRIV-03, PRIV-04, PRIV-05, PRIV-06, PRIV-07`

## Top 10 Risk Controls
1. `IAM-01` Use a strong password of at least 12 characters or a long passphrase - risk_score `64`, adjusted_score `64`
2. `IAM-02` Do not reuse passwords across accounts - risk_score `64`, adjusted_score `64`
3. `IAM-03` Use a secure password manager - risk_score `64`, adjusted_score `64`
4. `IAM-05` Enable multi-factor authentication for important accounts - risk_score `64`, adjusted_score `64`
5. `APP-01` Ensure websites are legitimate before entering credentials - risk_score `64`, adjusted_score `64`
6. `COM-03` Secure email account with strong password and MFA - risk_score `64`, adjusted_score `64`
7. `COM-12` Be cautious of links and attachments in messages - risk_score `64`, adjusted_score `64`
8. `NET-03` Change default router credentials - risk_score `64`, adjusted_score `64`
9. `DAT-04` Avoid sharing OTP codes - risk_score `64`, adjusted_score `64`
10. `IR-01` Define account recovery process - risk_score `64`, adjusted_score `64`

## Top 10 Quick Wins
1. `APP-01` Ensure websites are legitimate before entering credentials - risk_score `64`, recommendation_score `64`
2. `COM-12` Be cautious of links and attachments in messages - risk_score `64`, recommendation_score `64`
3. `NET-03` Change default router credentials - risk_score `64`, recommendation_score `64`
4. `DAT-04` Avoid sharing OTP codes - risk_score `64`, recommendation_score `64`
5. `DEV-01` Encrypt your mobile device - risk_score `48`, recommendation_score `48`
6. `DEV-04` Restrict app permissions - risk_score `48`, recommendation_score `48`
7. `DEV-14` Keep operating system up to date - risk_score `48`, recommendation_score `48`
8. `DEV-16` Use screen lock with timeout - risk_score `48`, recommendation_score `48`
9. `APP-04` Keep browser updated - risk_score `48`, recommendation_score `48`
10. `APP-14` Restrict camera and microphone access - risk_score `48`, recommendation_score `48`

## Notes
- No controls were deleted, merged, or renumbered.
- Similar controls are represented as duplicate clusters and hierarchy relationships for dashboard filtering.
- `confidence_level` is numeric from 1 to 5, and `adjusted_score` uses `priority_score * confidence_level / 5`.
- `review_frequency` is limited to `monthly` for critical/high and `quarterly` for medium/low.
