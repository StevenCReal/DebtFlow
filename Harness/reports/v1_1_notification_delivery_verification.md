# v1.1 Notification Delivery Verification

Date: 2026-06-30
Task: P19-030
Scope: Verify local notification permission, scheduling, and cleanup behavior for the local-only DebtFlow reminder system.

## Summary

P19-030 passed for local scheduling logic and simulator app-runtime sanity. The notification scheduler now has an injectable delivery center, allowing permission, cleanup, denial, and successful scheduling paths to be tested without depending on system permission prompts.

This remains a simulator/local verification pass, not a real-device delivery guarantee. A physical-device smoke test is still recommended before TestFlight or App Store work.

## Verified Behaviors

| Behavior | Result | Evidence |
|---|---|---|
| Notifications disabled produces no reminder requests | Pass | Existing planner test |
| Enabled due-date/payment/monthly-review preferences produce requests | Pass | Existing planner test |
| Inactive debts do not schedule due-date reminders | Pass | Existing planner test |
| Existing DebtFlow pending requests are cleaned before replacement | Pass | New delivery scheduler test |
| Non-DebtFlow pending identifiers are not removed | Pass | New delivery scheduler test |
| Empty replacement cleans old DebtFlow notifications without requesting authorization | Pass | New delivery scheduler test |
| Authorization denial prevents adding notification requests | Pass | New delivery scheduler test |
| Authorization approval adds localized notification payloads | Pass | New delivery scheduler test |
| iOS Simulator app target builds, installs, and launches | Pass | `xcodebuild` + `simctl install` + `simctl launch` |

## Implementation Note

The `UserNotificationsLocalScheduler` still talks to `UNUserNotificationCenter` in production. Its core behavior is delegated to `LocalNotificationDeliveryScheduler`, which accepts a `LocalNotificationDeliveryCenter`. Tests inject a fake center to validate the delivery contract while avoiding flaky OS permission state.

## Verification Commands

- `swift test`: passed with 71 tests in 12 suites.
- `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet`: passed.
- `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'platform=iOS Simulator,id=A2FCB264-BE92-47CE-80C6-A80A4BD35C15' -derivedDataPath /tmp/DebtFlowP19030DerivedData build -quiet`: passed.
- `xcrun simctl install A2FCB264-BE92-47CE-80C6-A80A4BD35C15 /tmp/DebtFlowP19030DerivedData/Build/Products/Debug-iphonesimulator/DebtFlow.app`: passed.
- `xcrun simctl launch A2FCB264-BE92-47CE-80C6-A80A4BD35C15 com.local.DebtFlow`: passed with PID `61330`.

## Simulator Limitation

The local `simctl privacy` service list did not expose a `notifications` permission service, so this pass could not pregrant or revoke notification permission through `simctl`. Permission and denial branches are covered by injected scheduler tests instead.

## Residual Risk

| Severity | Risk | Recommendation |
|---|---|---|
| Medium | Real-device delivery timing, Focus modes, notification summary, and OS settings can differ from simulator/test behavior. | Run one physical-device notification smoke test before external beta. |
| Low | Notification copy is localized but has not been seen as a delivered banner on device in this pass. | Capture a device screenshot during beta checklist work. |

## Decision

P19-030 is complete for simulator/local verification. Notification behavior is now test-covered at the scheduler boundary, and no backend, remote push, or external sync was introduced.
