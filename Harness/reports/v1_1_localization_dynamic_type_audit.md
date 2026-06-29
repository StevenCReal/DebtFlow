# v1.1 Localization and Dynamic Type Visual Audit

Date: 2026-06-29
Task: P19-004
Scope: English and Simplified Chinese visual audit on standard and compact iPhone simulators with large and accessibility-large content sizes.

## Summary

P19-004 passed with a repeatable UI screenshot harness and a focused accessibility polish fix.

The hardest configuration, iPhone SE + English + accessibility-large, now completes the 16-screen screenshot walkthrough. The audit also found a residual Dashboard entry-point risk: the Dashboard `Start review` button can sit close to the floating tab bar at extreme Dynamic Type sizes, so the repeatable walkthrough uses the Plan tab Review entry for Monthly Review coverage.

## Configurations Exercised

| Device | Language | Content size | Result | Output |
|---|---|---:|---|---|
| iPhone 17 | English | large | Pass | `/tmp/debtflow-screenshots/v1_1_audit_en_large` |
| iPhone 17 | zh-Hans | accessibility-large | Pass | `/tmp/debtflow-screenshots/v1_1_audit_zh_accessibility_large` |
| iPhone SE | zh-Hans | accessibility-large | Pass | `/tmp/debtflow-screenshots/v1_1_audit_se_zh_accessibility_large` |
| iPhone SE | English | accessibility-large | Pass after polish | `Harness/assets/v1_1_dynamic_type_audit/se_en_accessibility_large` |

## Product Fix Applied

- Moved Monthly Review navigation controls into a bottom `safeAreaInset`, so Back/Next/Complete remain reachable without forcing the user to scroll to the bottom of every review step.
- Increased tab-view scroll bottom padding for main screens so bottom content is less likely to be hidden behind the floating tab bar.

## Harness Improvements

- UI screenshot tests now load run configuration from `/tmp/debtflow-ui-test-config.json`.
- The harness supports English and zh-Hans labels.
- The harness uses longer coordinate-based scrolling for compact devices and larger content sizes.
- The Monthly Review screenshot path now starts from the Plan tab Review entry, avoiding false positives from duplicate Dashboard card text.

## Residual Findings

| Severity | Finding | Recommendation |
|---|---|---|
| Medium | Dashboard `Start review` can be partially exposed near the tab bar on iPhone SE with English accessibility-large text. | In a future polish task, move Monthly Review higher on Dashboard or add a compact top-level review action. |
| Low | Large English copy expands cards substantially on compact screens. | Continue using the screenshot harness for future copy changes. |
| Low | Multi-currency display is still proposal-only. | Keep implementation gated by the multi-currency planning model. |

## Verification

- `swift test`: passed with 68 tests.
- `xcodebuild test -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'platform=iOS Simulator,id=C57BA501-B2DF-4E55-BF18-137F6A51EAB1,arch=arm64' -derivedDataPath /tmp/DebtFlowUITestDerivedDataSE -only-testing:DebtFlowUITests/DebtFlowScreenshotUITests/testV11ScreenshotWalkthrough -quiet`: passed for iPhone SE English accessibility-large.

## Decision

P19-004 is complete. The app is acceptable for local v1.1 QA from a localization and Dynamic Type standpoint, with the Dashboard review-entry placement tracked as a future compact-layout polish item.
