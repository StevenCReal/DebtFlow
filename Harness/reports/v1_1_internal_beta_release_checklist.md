# v1.1 Internal Beta Release Checklist

Date: 2026-06-30
Task: P19-005
Risk: Red
Status: Checklist only
Release status: Not shipped, not uploaded, not submitted to TestFlight or App Store.

## Purpose

Prepare DebtFlow for a controlled internal beta readiness decision without performing any external release action.

This checklist records what must be true before anyone uploads a build, invites testers, submits a beta for review, or treats the app as externally releasable.

## Hard Stop

P19-005 does not authorize:

- App Store Connect upload.
- TestFlight distribution.
- External tester invitation.
- App Review submission.
- Public App Store release.
- Production bundle identifier change.
- Real-user data migration.
- Restore/import/overwrite implementation.

Those require an explicit release-track approval after this checklist is reviewed.

## Current Repo Findings

| Area | Current state | Release implication |
|---|---|---|
| Bundle identifier | `com.stevenchen.DebtFlow` | Must be registered/confirmed in Apple Developer before upload. |
| Development team | `92ADYB9LJW` in `project.yml` | Confirm it is the intended Apple Developer team. |
| Version | `MARKETING_VERSION = 1.1`, build `2` | Updated during internal beta preflight. |
| App icon | Temporary internal beta App Icon added | Approve for beta or replace with final artwork before upload. |
| Launch screen | `AppTarget/LaunchScreen.storyboard` exists | Pass for launch screen presence. |
| Screenshots | Internal screenshot packs exist under `Harness/assets` | Need App Store/TestFlight-ready device screenshots if distribution begins. |
| Privacy | Local-first app, no backend/auth/cloud | App privacy details still need formal App Store Connect answers. |
| Notifications | Local notification scheduler verified in simulator/tests | Physical-device notification banner smoke test still recommended. |
| Persistence | Codable JSON, backup export, restore proposal only | No destructive restore/import; schema versioning remains future hardening. |

## Apple Official References

- [TestFlight overview](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) notes internal and external tester flows and that external tester builds may require review.
- [Add internal testers](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/) describes internal tester group setup through App Store Connect users.
- [App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/) requires developers to know and disclose what data the app or third parties collect.
- [Creating Your Product Page](https://developer.apple.com/app-store/product-page/) describes App Store product-page screenshots and metadata expectations.
- [Upload app previews and screenshots](https://developer.apple.com/help/app-store-connect/manage-app-information/upload-app-previews-and-screenshots/) documents screenshot upload states in App Store Connect.
- [Add an app icon](https://developer.apple.com/help/app-store-connect/manage-app-information/add-an-app-icon/) documents app icon handling before upload.

## Release Track Decision

Choose one before doing any release work:

| Track | Meaning | Status |
|---|---|---|
| Local-only review | Continue simulator/device QA only; no App Store Connect upload. | Currently recommended |
| Internal TestFlight | Upload to App Store Connect and invite only App Store Connect internal testers. | Requires explicit approval |
| External TestFlight | Invite testers outside the App Store Connect team. | Requires explicit approval and likely beta review |
| App Store release | Public release path. | Out of scope |

## Signing and Build Checklist

| Item | Status | Owner | Notes |
|---|---|---|---|
| Confirm Apple Developer account/team | pending | Human | Verify `DEVELOPMENT_TEAM` is correct. |
| Choose production/beta bundle ID | pending | Human/Release | Replace `com.local.DebtFlow` before upload. |
| Configure App ID capabilities | pending | Release | Local notifications only; no push notification entitlement unless remote push is introduced. |
| Confirm code signing style | pending | Release | Current project uses automatic signing. |
| Set marketing version/build number | pending | Release | Decide `1.1` vs `1.0` beta semantics. |
| Archive on Release config | pending | Release | Use Xcode archive only after approval. |
| Export/upload only after approval | blocked | Human | P19-005 does not upload. |
| Release archive | done | Local archive passed for version `1.1` build `2`; see `v1_1_internal_beta_preflight.md`. |

## App Icon and Assets Checklist

| Item | Status | Notes |
|---|---|---|
| App icon concept approved | pending | No production icon exists in project config. |
| iOS app icon asset catalog added | pending | `ASSETCATALOG_COMPILER_APPICON_NAME` is empty. |
| Icon verified on home screen | pending | Requires simulator/device install after icon exists. |
| Launch screen verified | done | Branded launch storyboard exists. |
| No placeholder/empty asset references | pending | Recheck before archive. |

## Metadata Checklist

| Item | Draft |
|---|---|
| App name | DebtFlow |
| Subtitle | Local debt payoff planner |
| Category | Finance |
| Age rating | To be completed in App Store Connect |
| Support URL | `https://stevencreal.github.io/DebtFlow/support/` |
| Marketing URL | optional/pending |
| Privacy Policy URL | `https://stevencreal.github.io/DebtFlow/privacy/` |
| Copyright | pending |
| Review notes | Explain local-only data, no bank sync, no financial advice, simulator-tested local notifications |

## Draft Description

DebtFlow is a local-first debt payoff planner that helps users organize debts, cash flow, repayment strategies, payments, monthly reviews, milestones, scenarios, and local exports. DebtFlow does not connect to bank accounts, provide credit scoring, recommend loans, or upload financial data to a server.

## Privacy Checklist

| Item | Status | Notes |
|---|---|---|
| Data collection inventory | draft | Current app stores data locally and has no backend. |
| Third-party SDK inventory | pending | Confirm no analytics/ads/crash SDKs are added before release. |
| App privacy answers | pending | Must be completed in App Store Connect before release. |
| Privacy policy URL | GitHub Pages prepared | Enable GitHub Pages from `/docs` to publish the privacy page. |
| Local backup warning | done | Backup export warns about sensitive local JSON. |
| No tracking | expected | Confirm no tracking SDKs or identifiers before submission. |
| No bank sync/auth/cloud | done | Product boundary preserved. |

Recommended privacy label direction, subject to final App Store Connect review: `Data Not Collected`, if no analytics, crash reporting, tracking, backend, or third-party collection is introduced. This must be rechecked before upload.

## Screenshot Checklist

Current internal screenshots exist:

- `Harness/assets/v1_1_screenshots`
- `Harness/assets/v1_1_dynamic_type_audit/se_en_accessibility_large`

Before distribution, prepare screenshots that are:

| Requirement | Status | Notes |
|---|---|---|
| Captured from actual app UI | partial | Existing harness screenshots qualify for internal docs. |
| App Store device sizes selected | pending | Choose required iPhone sizes in App Store Connect. |
| English screenshot set | partial | Existing guide set is zh-Hans-oriented unless regenerated with English config. |
| Simplified Chinese screenshot set | partial | Existing primary set is available. |
| No personal/real financial data | pending | Use sample data only. |
| Shows core workflows | partial | Dashboard, Plan, Quick Payment, Monthly Review, Profile export covered. |
| Screenshot captions/metadata | pending | Required only if preparing product page assets. |

## Beta Tester Setup Checklist

| Item | Status | Notes |
|---|---|---|
| Tester group definition | pending | Internal team only unless external approved. |
| Tester instructions | draft | Use `Harness/reports/v1_1_user_guide.md`. |
| Feedback capture | done | Use `Harness/reports/v1_1_beta_feedback_template.md`. |
| Known issues shared | pending | Include Dashboard compact-layout note, real-device notification smoke test, no restore/import. |
| Test data guidance | pending | Instruct testers not to enter highly sensitive real data in early beta. |
| Support contact | pending | Human to choose channel. |

## Pre-Beta QA Gate

| Gate | Status | Evidence |
|---|---|---|
| Unit/regression tests | pass | `swift test` passed with 71 tests in P19-030. |
| Generic simulator build | pass | P19-030 report. |
| Concrete simulator launch | pass | P19-030 report. |
| Screenshot walkthrough | pass | P19-002/P19-003. |
| Dynamic Type/localization audit | pass with residual issue | P19-004. |
| Notification delivery verification | pass with device residual | P19-030. |
| Persistence strategy | pass | P19-020. |
| Feedback capture template | pass | P19-040. |
| Physical-device smoke test | pending | Required before broader beta. |
| App icon/home screen check | pending | Blocked by missing app icon. |
| Release archive | pass | Version `1.1` build `2` archive created locally. |

## Known Blockers Before Upload

| Blocker | Severity | Required action |
|---|---|---|
| Local bundle ID `com.local.DebtFlow` | High | Replace with owned bundle ID. |
| Temporary app icon needs approval | Medium | Approve beta icon or replace with final artwork. |
| App Store privacy answers not completed | High | Complete data inventory and App Store Connect privacy details. |
| Privacy policy/support URL not hosted | Medium/High | Enable GitHub Pages from `/docs` and verify both URLs before upload/review. |
| Physical-device notification banner not captured | Medium | Run one real-device smoke test. |
| No explicit release approval | High | Human must approve upload/distribution. |

## Not Required For Internal Local QA

These are not blockers for continuing local simulator/device QA:

- Public App Store product page.
- External TestFlight beta review.
- Production privacy policy URL.
- Store marketing screenshots.
- App Store Review notes.

They become blockers if distribution begins.

## Approval Record

Do not fill this until the user explicitly approves release-track action.

```markdown
Release-track approval:
Approver:
Date:
Approved track:
Approved actions:
Excluded actions:
Commit/build:
Notes:
```

## Decision

P19-005 is complete as a checklist. DebtFlow is not externally released. The next release-track action is blocked until explicit human approval and until the bundle ID, app icon, privacy metadata, and tester setup gaps are closed.
