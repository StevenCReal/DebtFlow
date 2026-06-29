# DebtFlow v1.0 Postmortem

Date: 2026-06-29  
Phase: Phase 19  
Task ID: P19-001  
Status: Complete for planning review  
Scope: Postmortem only. No new app features implemented.

## Summary

DebtFlow v1.0 reached a complete local-first implementation harness covering onboarding, dashboard, accounts, cash flow, planning, simulation, payment tracking, milestones, profile/settings, local notifications, CSV export, privacy/disclaimer surfaces, localization, persistence, tests, and an installable Xcode app target.

After the formal P18 release review, additional local polish closed important practical gaps:

- Shared app state now coordinates debts, cash flow, payments, and preferences across tabs.
- Onboarding completion persists locally.
- Profile notification switches now trigger local reminder scheduling.
- The last simulation scenario is remembered.
- Milestones derive from local progress instead of fixed sample milestones.
- Profile exposes local CSV share exports.
- Main tab scroll views include bottom padding for the floating iOS tab bar.
- Simulator screenshots confirmed localized onboarding and Dashboard display.

Current verification status:

- `swift test`: 50 tests passing.
- Xcode iOS Simulator app build: passing.
- Simulator launch: verified on iOS 26.5 iPhone 17.
- Screenshots:
  - `/tmp/debtflow-screenshots/debtflow-launch-app.png`
  - `/tmp/debtflow-screenshots/debtflow-dashboard-padding-wait.png`

## What Went Well

- The harness structure kept scope disciplined from Phase 0 through Phase 18.
- The local-first product boundary remained intact: no backend, auth, bank sync, credit scoring, loan recommendations, or user-facing AI was introduced.
- Core repayment logic was isolated in services and remained testable.
- Codable JSON persistence was sufficient for v1.0 local simulator review.
- Localization issues were caught during simulator review and fixed at the Xcode resource packaging level.
- The project ended with both package-level tests and app-target builds passing.
- P18 post-release local polish converted several "implemented but not fully wired" surfaces into usable app flows.

## What Did Not Go Smoothly

- The app initially lacked an installable Xcode app target, so early phases could only verify Swift package compilation.
- Xcode target resource packaging initially omitted localization files, causing incorrect simulator text.
- Several features were implemented at service/ViewModel level before being fully connected to shared app state.
- Harness status documents fell behind after P18 local polish and needed Phase 19 reconciliation.
- Manual visual QA was delayed until after app-target creation and localization packaging fixes.
- `final_v1_report.md` still reflects the P18 moment and not all later local polish.

## Bugs Or Gaps Found Late

| Area | Finding | Status |
|---|---|---|
| Localization packaging | App target did not include `.lproj` resources. | Fixed in P18. |
| Shared state | Feature tabs used independent sample-backed ViewModels. | Fixed after P18. |
| Onboarding | Completion state did not persist. | Fixed after P18. |
| Notifications | Profile switches did not schedule real local reminders. | Fixed after P18. |
| Simulation | Last scenario was temporary only. | Fixed after P18. |
| Milestones | Displayed fixed sample progress. | Fixed after P18. |
| CSV export | Export service existed, but no share UI existed. | Fixed after P18. |
| Tab layout | Floating tab bar could cover bottom content. | Fixed after P18. |

## Technical Assessment

Architecture remains reasonable for v1.0:

- SwiftUI views own presentation and local interaction state.
- ViewModels coordinate screen state and persistence calls.
- Repayment planning logic stays in `Services`.
- Codable JSON stores remain local-only and testable.
- Xcode project is generated from `project.yml`.

Main technical debt:

- Codable JSON has no explicit migration/versioning strategy yet.
- Shared app state is pragmatic but still coarse-grained.
- Local notification delivery needs deeper real-device verification.
- Manual UI regression coverage is mostly screenshot-based and not automated.
- App Store/TestFlight packaging is not started.

## Product Assessment

DebtFlow v1.0 meets the original local-first planning goal:

- Users can enter debts and cash flow.
- Users can compare repayment strategies.
- Users can record payments and see progress.
- Users can inspect milestones and export CSV files.
- Users can review privacy and planning disclaimer content.

The product still needs real user walkthroughs before external distribution:

- Confirm input flows feel natural.
- Confirm empty states are understandable.
- Confirm destructive delete affordance is sufficiently clear.
- Confirm Chinese and English copy fits smaller devices and larger Dynamic Type settings.
- Confirm notification permission flow feels respectful.

## Safety Review

No prohibited features were added. The app avoids:

- Bank sync.
- Authentication.
- Credit scoring.
- Loan recommendations.
- Credit repair claims.
- User-facing AI chat.
- Guaranteed financial outcomes.

Planning language should continue to use estimated/projected framing.

## Process Lessons

- Create the installable Xcode app target earlier in future iOS projects.
- Verify resource packaging immediately after adding localization.
- Keep harness status files updated after ad hoc polish, not only after formal phases.
- Treat "service exists" and "user can complete flow" as separate readiness checks.
- Add simulator screenshots to release gates once an app target exists.
- Keep post-v1 scope explicit before implementing v1.1 work.

## Final Judgment

v1.0 is complete for local simulator review and internal planning. It is not yet an external distribution release. Phase 19 should close documentation, reconcile harness status, and propose v1.1 scope without implementing new app features.
