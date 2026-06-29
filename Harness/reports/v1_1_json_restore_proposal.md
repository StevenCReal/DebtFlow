# DebtFlow v1.1 JSON Restore Proposal

Date: 2026-06-29  
Task ID: V1.1-014  
Risk: Red  
Status: Proposal only  
Implementation status: Not implemented

## Purpose

DebtFlow now supports local JSON backup export. Restore is riskier because it can overwrite or alter real user financial records. v1.1 should not implement destructive restore until the preview and confirmation behavior is explicit and tested.

## Proposed Restore Principles

1. Restore must be user-initiated.
2. The app must preview backup contents before changing local data.
3. The default action should be cancel, not overwrite.
4. The user must confirm overwrite with explicit language.
5. The app must validate schema version and required fields.
6. The app must never merge unknown data silently.
7. The app must create a fresh backup of current local data before overwrite.

## Restore Flow

1. User chooses "Restore from backup".
2. File picker allows JSON only.
3. App parses the file into a non-mutating preview model.
4. Preview shows:
   - backup export date
   - debt count
   - payment count
   - monthly review count
   - base currency/preference summary
   - schema version
5. App validates:
   - supported schema version
   - valid UUIDs
   - non-negative balances/payments
   - valid dates
   - known debt/payment strategy enum values
6. User must confirm:
   - "This will replace current local DebtFlow data on this device."
7. App writes a pre-restore backup file.
8. App overwrites local stores in a controlled order.
9. App reloads state and shows completion or error.

## Confirmation Copy

English:

"Restore will replace the DebtFlow data currently stored on this device with the selected backup. Create and keep a current backup before continuing."

Simplified Chinese:

"恢复会用所选备份替换当前保存在本设备上的 DebtFlow 数据。继续前请先创建并保留当前备份。"

## Validation Rules

- Reject unsupported schema versions.
- Reject missing debts/cashFlow/payments/preferences/monthlyReviews keys.
- Reject negative debt balances, original balances, minimum payments, or payment amounts.
- Reject invalid APR below 0.
- Clamp or reject due days outside 1...31; preferred behavior: reject with preview error.
- Reject backup files that cannot decode fully.
- Do not partially restore decoded sections.

## Store Write Strategy

Preferred implementation:

1. Write current state to a timestamped pre-restore backup.
2. Write restored debts.
3. Write restored cash flow.
4. Write restored payments.
5. Write restored preferences.
6. Write restored monthly reviews.
7. Reload app state.

Residual risk: JSON stores are sequential, not transactional. If a write fails mid-restore, the app needs an error recovery path. A future implementation should consider writing to staging files first, then replacing final files.

## Not Included in v1.1 Proposal

- Cloud restore.
- Automatic backup syncing.
- Partial merge.
- Conflict resolution.
- Bank data import.
- CSV import.
- Restore from unknown future schema versions.

## Required Implementation Tests

- Valid backup previews without mutating stores.
- Unsupported schema is rejected.
- Negative balances/payments are rejected.
- Missing required fields are rejected.
- Confirmation is required before overwrite.
- Pre-restore backup is written before overwrite.
- Successful restore writes all stores.
- Failed restore surfaces an error and does not claim success.

## Gate Decision

V1.1-014 passes as proposal-only work. Restore implementation remains blocked until the user explicitly approves a separate red implementation task with the above tests.
