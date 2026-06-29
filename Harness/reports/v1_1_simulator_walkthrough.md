# DebtFlow v1.1 Simulator Walkthrough

Date: 2026-06-29 22:13 HKT  
Task ID: P19-002  
Device: iPhone 17 Simulator, iOS 26.5  
Status: Partial pass

## Summary

The simulator walkthrough verified launch/onboarding, Dashboard, Dashboard-to-Plan navigation, Plan strategy explanation visibility, and the Monthly Review flow from start through completion.

The walkthrough did not fully cover Quick Payment, Scenario Comparison, Backup Export, or every bottom-tab screen because local GUI coordinate clicking is blocked by macOS Accessibility permission for `osascript`, and `simctl` does not provide a tap command. Accessibility element clicking worked for visible buttons and sheets.

## Verified Paths

| Area | Result | Evidence |
|---|---|---|
| First launch onboarding | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/01-launch-dashboard.png` |
| Dashboard after onboarding | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/02-dashboard.png` |
| Time-aware greeting | Pass | Dashboard showed `晚上好` at 22:09-22:12 HKT |
| Dashboard `查看计划` CTA | Pass | Button navigated to Plan |
| Plan strategy explanation | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/03-plan-avalanche.png` |
| Dashboard relaunch | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/04-dashboard-relaunch.png` |
| Monthly Review cash-flow step | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/05-monthly-review-cashflow.png` |
| Monthly Review payment step | Pass with compact-screen note | `/tmp/debtflow-screenshots/v1_1_walkthrough/06-monthly-review-payments.png` |
| Monthly Review balance step | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/07-monthly-review-balances.png` |
| Monthly Review summary step | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/08-monthly-review-summary.png` |
| Monthly Review completion result | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/09-monthly-review-complete.png` |
| Dashboard after review close | Pass | `/tmp/debtflow-screenshots/v1_1_walkthrough/10-dashboard-after-review.png` |

## Observations

- On a fresh install, the first visible screen is onboarding, not Dashboard. This is expected behavior.
- The Dashboard greeting matched local evening time.
- The Dashboard `查看计划` CTA worked and selected the Plan tab.
- Plan now explains the selected strategy. Avalanche copy is visible and understandable in Simplified Chinese.
- Monthly Review can be completed without editing values.
- Monthly Review payment step is usable, but the third debt card is partly below the fold on iPhone 17. This should be included in the later compact-screen visual audit.

## Not Fully Covered

- Quick Payment sheet.
- Scenario Comparison sheet.
- Backup JSON export ShareLink.
- Accounts, Cash Flow, Milestones, Profile, and Simulation full-tab walkthrough.
- Strategy segmented-control switching by simulator coordinate tap.

## Tooling Limitation

- `xcrun simctl io` supports screenshots and video but not tap injection.
- `computer-use` accessibility clicking worked for visible accessibility elements.
- `computer-use` coordinate clicking returned `noWindowsAvailable` for Simulator coordinates.
- `osascript` coordinate clicking was blocked because `osascript` does not have macOS Accessibility access.

## Gate Decision

Partial pass. P19-002 should remain open until the missing tabs and v1.1 surfaces are either manually captured with GUI click access or covered by a dedicated UI test/screenshot harness.
