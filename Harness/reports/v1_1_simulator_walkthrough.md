# DebtFlow v1.1 Simulator Walkthrough

Date: 2026-06-29 22:25 HKT  
Task ID: P19-002  
Device: iPhone 17 Simulator, iOS 26.5  
Status: Pass

## Summary

The simulator walkthrough verified launch/onboarding, Dashboard, Dashboard-to-Plan navigation, Plan strategy explanations, Plan actions, Quick Payment, Scenario Comparison, Monthly Review, bottom-tab navigation, and Profile export/backup surfaces.

Manual GUI coordinate clicking was unreliable in the local macOS environment, so a dedicated `DebtFlowUITests` screenshot harness was added. The harness writes repeatable screenshots to `/tmp/debtflow-screenshots/v1_1_ui_tests`.

## Verified Paths

| Area | Result | Evidence |
|---|---|---|
| Dashboard | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/01-dashboard.png` |
| Plan avalanche strategy | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/02-plan-avalanche.png` |
| Plan snowball strategy | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/03-plan-snowball.png` |
| Plan custom strategy | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/04-plan-custom.png` |
| Plan actions | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/05-plan-actions.png` |
| Quick Payment | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/06-quick-payment.png` |
| Scenario Comparison | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/07-scenario-comparison.png` |
| Monthly Review cash-flow step | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/08-monthly-review-cashflow.png` |
| Monthly Review payment step | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/09-monthly-review-payments.png` |
| Monthly Review balance step | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/10-monthly-review-balances.png` |
| Monthly Review summary step | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/11-monthly-review-summary.png` |
| Plan tab | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/12-plan-tab.png` |
| Milestones tab | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/13-milestones.png` |
| Accounts tab | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/14-accounts.png` |
| Profile tab | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/15-profile.png` |
| Profile export and JSON backup warning | Pass | `/tmp/debtflow-screenshots/v1_1_ui_tests/16-profile-export.png` |

## Observations

- On a fresh install, the first visible screen is onboarding, not Dashboard. This is expected behavior.
- The Dashboard greeting matched local evening time.
- The Dashboard `查看计划` CTA worked and selected the Plan tab.
- Plan explains avalanche, snowball, and custom strategies in Simplified Chinese.
- Quick Payment opens from Plan and shows minimum, recommended, and custom-payment controls.
- Scenario Comparison opens from Plan and shows current, conservative, aggressive, and custom scenarios.
- Monthly Review can be advanced through all four steps without editing values.
- Profile export area shows debt CSV, payment CSV, JSON backup, and sensitive-data warning copy.

## Tooling Limitation

- `xcrun simctl io` supports screenshots and video but not tap injection.
- `computer-use` accessibility clicking worked for visible accessibility elements.
- `computer-use` coordinate clicking returned `noWindowsAvailable` for Simulator coordinates.
- `osascript` coordinate clicking was blocked because `osascript` does not have macOS Accessibility access.
- UI screenshot coverage is now repeatable through `DebtFlowUITests`.

## Gate Decision

Pass. P19-002 is complete for simulator screenshot coverage. Real-device notification behavior and App Store/TestFlight release readiness remain separate tasks.
