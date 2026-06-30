# v1.1 Persistence Strategy Evaluation

Date: 2026-06-30
Task: P19-020
Scope: Evaluate staying with local Codable JSON versus migrating to SwiftData. No migration or storage implementation changes were made.

## Recommendation

Keep DebtFlow on the current Codable JSON persistence layer for v1.1 and the next internal beta hardening pass.

Do not migrate to SwiftData until the app has:

1. Explicit persistence schema versioning.
2. A tested migration registry.
3. A pre-migration backup path.
4. A restore/recovery strategy for failed migration.
5. A clear reason SwiftData materially improves the product beyond local JSON.

The current app is small, local-first, and value-model based. Codable JSON keeps the data path easy to inspect, export, test, and recover. Migrating now would add risk without solving an urgent user problem.

## Current Persistence Shape

DebtFlow stores local data in separate JSON files under Application Support:

| Store | File | Current role |
|---|---|---|
| `DebtStore` | `debts.json` | Debt accounts, active/archive state, balances, priorities |
| `CashFlowStore` | `cash-flow.json` | One cash-flow snapshot |
| `PaymentStore` | `payments.json` | Payment history |
| `UserPreferencesStore` | `user-preferences.json` | Currency, strategy, onboarding, notification settings, last simulation |
| `MonthlyReviewStore` | `monthly-reviews.json` | Monthly review history |

The app also exports `DebtFlowBackup` JSON with `schemaVersion = 1`, covering debts, cash flow, payments, preferences, and monthly reviews.

## Why JSON Still Fits

| Criterion | Codable JSON | SwiftData |
|---|---|---|
| Current app complexity | Good fit: small datasets and whole-file saves are acceptable | More infrastructure than needed |
| Local-first privacy | Strong: plain local files, no framework sync assumptions | Strong if configured locally, but needs more operational care |
| Debuggability | Excellent: files are inspectable and match backup/export mental model | Lower: persistent store is less transparent |
| Testability | Excellent: temp directories and protocol-backed stores already work | Possible, but needs model container setup and migration tests |
| Backup/restore alignment | Excellent: same Codable models power backup export | Requires mapping or exporting from SwiftData models |
| Migration risk today | Low if no schema changes; moderate when fields are added | Higher because initial migration must preserve every existing JSON file |
| Query needs | Low: current app loads arrays and filters in memory | Better if data grows significantly |

## SwiftData Benefits, But Not Yet

SwiftData could become useful if DebtFlow grows into:

- Large payment history with filtering/search/sorting at scale.
- Rich relationship queries between reviews, payments, debts, and future imports.
- Edit history, audit trails, or conflict resolution.
- More complex import/restore workflows.

Those are not v1.1 needs. The app currently benefits more from clear file boundaries and predictable backups.

## Main JSON Risks

| Risk | Level | Mitigation |
|---|---|---|
| No explicit schema version for local store files | Yellow | Add a local persistence manifest in P19-021. |
| Sequential multi-file writes are not transactional | Yellow | Add staged writes for multi-store operations such as restore or monthly review completion. |
| Corrupt JSON file can fail full app load for that store | Yellow | Add decode-error handling, quarantine copy, and user-visible recovery path. |
| Future multi-currency fields need defaults | Yellow | Use custom decoders that default new fields from current preferences. |
| Backup schema and local file schema could drift | Yellow | Version both and test round trips. |

## Proposed P19-021: JSON Versioning and Migration Plan

If continuing local JSON, the next data-safety task should be documentation plus small infrastructure, not a database switch:

1. Add `persistence-manifest.json` with:
   - `schemaVersion`
   - `createdAt`
   - `lastMigratedAt`
   - per-file version metadata if needed
2. Define `currentLocalSchemaVersion = 1`.
3. Add a `LocalPersistenceMigration` protocol:
   - `fromVersion`
   - `toVersion`
   - `migrate(directoryURL:) throws`
4. Require every migration to:
   - create a timestamped backup first
   - write staged files before replacing final files
   - fail closed without claiming success
5. Add tests for:
   - missing manifest defaults to v1
   - unknown future version is rejected
   - migration creates pre-migration backup
   - migration preserves existing files
   - corrupt file surfaces a recoverable error

## SwiftData Migration Gate

Reconsider SwiftData only when at least one of these is true:

- The app needs indexed queries that are awkward or slow with JSON arrays.
- Data volume makes whole-file saves visibly slow.
- Restore/import requires durable staging beyond simple file replacement.
- A future feature needs stronger relationship modeling than current value structs.

Before any SwiftData implementation, require a red/yellow migration gate with:

- JSON-to-SwiftData import test fixtures for all current files.
- Round-trip backup export from SwiftData-backed state.
- Downgrade/rollback plan or explicit unsupported-downgrade decision.
- Manual test plan using a populated existing JSON app directory.
- User-facing backup recommendation before migration.

## Interaction With Future Work

| Future work | Persistence implication |
|---|---|
| Multi-currency | Add backwards-compatible fields first; default from `UserPreferences.currencyCode`; no SwiftData dependency required. |
| Restore implementation | Needs staged writes and validation before any store technology change. |
| CSV import | Can append to JSON arrays after preview/validation; no SwiftData dependency required. |
| Internal beta | JSON is easier to inspect and recover during early tester support. |

## Decision

P19-020 is complete. DebtFlow should stay on Codable JSON for now. The next persistence task should be P19-021, explicit local schema versioning and migration planning, before any SwiftData migration or destructive restore/import implementation.
