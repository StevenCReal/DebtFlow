# v1.1 Internal Beta Release Preflight

Date: 2026-06-30
Scope: Begin internal beta release preparation after checklist approval. No upload, TestFlight distribution, App Review submission, or external release was performed.

## Summary

Internal beta release preparation has started. The local project now archives as version `1.1` build `2`, and the Release archive path succeeds on this machine.

The next blockers are human-owned release identity and asset decisions:

1. Replace `com.local.DebtFlow` with an owned bundle identifier.
2. Confirm the Apple Developer team is the intended team.
3. Add/approve an App Icon asset.
4. Provide privacy/support URLs if App Store Connect/TestFlight distribution begins.
5. Confirm whether to upload to internal TestFlight.

## What Changed

- Updated `project.yml` to set:
  - `MARKETING_VERSION = 1.1`
  - `CURRENT_PROJECT_VERSION = 2`
- Updated generated Info.plist handling so:
  - `CFBundleShortVersionString = $(MARKETING_VERSION)`
  - `CFBundleVersion = $(CURRENT_PROJECT_VERSION)`
- Regenerated `DebtFlow.xcodeproj` with XcodeGen.

## Verification

| Check | Result | Evidence |
|---|---|---|
| XcodeGen project generation | Pass | `xcodegen generate` |
| Release archive | Pass | `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -configuration Release -destination 'generic/platform=iOS' archive -archivePath /tmp/DebtFlowInternalBeta.xcarchive -quiet` |
| Archive version | Pass | Archive Info.plist reports `CFBundleShortVersionString = 1.1`, `CFBundleVersion = 2` |
| Archive signing | Pass locally | Archive signed with Apple Development identity for team `92ADYB9LJW` |
| Swift tests | Pass | `swift test` passed with 71 tests |
| Generic simulator build | Pass | `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` |

## Current Archive Identity

| Field | Value |
|---|---|
| Bundle ID | `com.local.DebtFlow` |
| Version | `1.1` |
| Build | `2` |
| Team | `92ADYB9LJW` |
| Signing identity | `Apple Development: schen1998@outlook.com (995BGH59H5)` |

## Remaining Blockers Before Upload

| Blocker | Required input/action |
|---|---|
| Bundle ID is local | Provide the owned bundle identifier to use, for example `com.yourdomain.DebtFlow`. |
| App Icon missing | Provide/approve an icon direction, or allow a temporary internal beta icon. |
| App Store Connect app record | Confirm whether the app record exists or should be created manually. |
| Privacy/support URLs | Provide URLs if moving beyond local-only QA. |
| Upload approval | Explicitly approve an upload action after blockers are resolved. |

## Recommended Next Action

Ask the human owner for:

```text
1. Desired bundle identifier:
2. Confirm Apple Developer team ID 92ADYB9LJW is correct: yes/no
3. App Icon direction or permission to create a temporary internal beta icon:
4. Support URL:
5. Privacy Policy URL:
6. Confirm whether to proceed to internal TestFlight upload after blockers are fixed: yes/no
```

## Decision

Internal beta release preparation is partially complete. Local Release archive is healthy and versioned as `1.1 (2)`. Upload/distribution remains blocked by release identity/assets and explicit upload approval.
