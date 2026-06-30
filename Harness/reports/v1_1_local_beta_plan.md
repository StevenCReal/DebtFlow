# v1.1 Local Beta Plan

Date: 2026-06-30
Decision: Use local beta testing first. Do not continue TestFlight upload until Apple Developer Program/App Store Connect access is available.

## Current Local Beta Assets

| Asset | Status |
|---|---|
| Xcode project | Ready at `DebtFlow.xcodeproj` |
| App scheme | `DebtFlow` |
| Bundle ID | `com.stevenchen.DebtFlow` |
| Version/build | `1.1 (2)` |
| Local archive | Ready at `/tmp/DebtFlowInternalBeta.xcarchive` |
| Local IPA export | Ready at `/tmp/DebtFlowInternalBetaExport/DebtFlow.ipa` |
| GitHub Pages privacy URL | Live |
| GitHub Pages support URL | Live |
| TestFlight upload | Deferred; blocked by App Store Connect provider access |

## Recommended Local Test Path

1. Open `DebtFlow.xcodeproj` in Xcode.
2. Select the `DebtFlow` scheme.
3. Select an iPhone simulator or a plugged-in iPhone.
4. Press Run.
5. If using a physical iPhone with free signing, trust the developer profile on the device if prompted.
6. Run the smoke checklist below.

## Local Smoke Checklist

| Area | Check |
|---|---|
| Launch | App opens without long blank screen beyond expected first build/install delay |
| Onboarding | Can complete onboarding and return to main tabs |
| Dashboard | Greeting matches local time; CTA navigation works |
| Accounts | Add/edit/archive/delete debt behavior is clear |
| Cash Flow | Income/expense/payment capacity edits persist locally |
| Plan | Strategy explanation is visible and understandable |
| Simulation | Scenario changes update projections |
| Payment | Quick payment recording updates debt progress |
| Monthly Review | Review entry and history work |
| Profile | Settings persist; CSV export opens share sheet |
| Localization | English and Simplified Chinese copy render correctly |
| Dynamic Type | Largest common text sizes do not block core flows |
| Notifications | Physical-device banner delivery remains a manual check |

## Deferred Until Paid/App Store Connect Access

- TestFlight upload.
- Internal tester invitations.
- App Store Connect app metadata completion.
- App Review or public release.

## Decision

Local beta is the active release path. TestFlight is parked until App Store Connect access exists.
