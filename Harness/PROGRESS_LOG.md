# Progress Log

Date: 2026-06-28  
Phase: Phase 0  
Task: P0-001  
What changed: Created the DebtFlow engineering harness, policies, agent role files, RAG/memory layer, LLMOps files, work board, status files, reports, and templates.  
Verification: File presence check. No build/test command applicable yet.  
Decision: Phase 0 passes gate with documented limitation that no app target exists yet.  
Next: Manager review P1-001.

Date: 2026-06-28  
Phase: Phase 1  
Task: P1-001  
What changed: Added `Package.swift`, core models, centralized sample data, `RepaymentPlanner`, and 14 repayment planner tests.  
Verification: `swift test` passed with 14 tests.  
Decision: Phase 1 passes gate.  
Next: Manager review P2-001 persistence.

Date: 2026-06-28  
Phase: Phase 2  
Task: P2-001  
What changed: Added local Codable JSON stores for debts, cash flow, payments, and user preferences with injectable directories and tests.  
Verification: `swift test` passed with 19 tests.  
Decision: Phase 2 passes gate.  
Next: Manager review P3-001 ViewModels.

Date: 2026-06-28  
Phase: Phase 3  
Task: P3-001  
What changed: Added ViewModels for dashboard, plan, accounts, cash flow, milestones, settings, onboarding, simulation, and payment history.  
Verification: `swift test` passed with 28 tests.  
Decision: Phase 3 passes gate.  
Next: Phase 4 design system and reusable components.

Date: 2026-06-28  
Phase: Phase 4  
Task: P4-001  
What changed: Added SwiftUI design tokens and reusable components including summary, metric, recommendation, milestone timeline, progress bar, debt card, section header, empty state, primary button, form row, and amount text.  
Verification: `swift test` passed with 30 tests.  
Decision: Phase 4 passes gate.  
Next: Manager review P5-001 app shell and navigation.

Date: 2026-06-28  
Phase: Phase 5  
Task: P5-001  
What changed: Added `DebtFlowApp`, `RootTabView`, five localized tab placeholders, English and Simplified Chinese strings, and app shell tests.  
Verification: `swift test` passed with 32 tests.  
Decision: Phase 5 passes gate.  
Next: Manager review P6-001 onboarding.

Date: 2026-06-28  
Phase: Phase 6  
Task: P6-001  
What changed: Added localized onboarding flow, `AppRootView`, onboarding state wiring, Swift Observation support for onboarding, and app shell instantiation tests.  
Verification: `swift test` passed with 32 tests.  
Decision: Phase 6 passes gate.  
Next: Manager review P7-001 Dashboard.

Date: 2026-06-28  
Phase: Phase 7  
Task: P7-001  
What changed: Added localized Dashboard screen using `DashboardViewModel`, currency/percent formatters, design system cards, cash flow snapshot, motivation card, and recent activity.  
Verification: `swift test` passed with 34 tests.  
Decision: Phase 7 passes gate.  
Next: Manager review P8-001 Accounts + Debt CRUD; permanent deletion requires explicit approval.

Date: 2026-06-28  
Phase: Phase 8  
Task: P8-001  
What changed: Added localized Accounts screen, debt add/edit form, archive, mark-paid-off, and explicitly approved permanent delete with confirmation.  
Verification: `swift test` passed with 35 tests.  
Decision: Phase 8 passes gate; permanent delete was human-approved and recorded.  
Next: Manager review P9-001 Cash Flow.

Date: 2026-06-28  
Phase: Phase 9  
Task: P9-001  
What changed: Added localized Cash Flow editor, Dashboard edit sheet, observable CashFlowViewModel support, and localized planning-purpose copy.  
Verification: `swift test` passed with 35 tests.  
Decision: Phase 9 passes gate.  
Next: Manager review P10-001 Plan + Strategy.

Date: 2026-06-28  
Phase: Phase 10  
Task: P10-001  
What changed: Added localized Plan screen, strategy picker, recommendation list, plan summary, underfunded notice, and Plan tab routing.  
Verification: `swift test` passed with 35 tests.  
Decision: Phase 10 passes gate; repayment algorithm unchanged.  
Next: Manager review P11-001 Simulation.

Date: 2026-06-28  
Phase: Phase 11  
Task: P11-001  
What changed: Added localized Simulation sheet launched from Plan with payment adjustment, reserve contribution, strategy selection, projected payoff months, estimated interest, and difference summaries.  
Verification: `swift test` passed with 36 tests.  
Decision: Phase 11 passes gate; simulation reuses existing repayment planner assumptions and uses projected/estimated copy.  
Next: Manager review P12-001 Payment Tracking.

Date: 2026-06-28  
Phase: Phase 12  
Task: P12-001  
What changed: Added localized Payment Entry sheet from Plan, `PaymentRecordingViewModel`, local payment persistence, debt balance updates, paid-off handling, and Dashboard recent activity based on real payments.  
Verification: `swift test` passed with 38 tests.  
Decision: Phase 12 passes gate; payment tracking uses local-only stores and keeps balance updates in ViewModels.  
Next: P13-001 Milestones under today's yellow auto-continue approval.

Date: 2026-06-28  
Phase: Phase 13  
Task: P13-001  
What changed: Added localized Milestones screen, progress summary, current focus card, completed/locked metrics, timeline routing, and ViewModel progress helpers.  
Verification: `swift test` passed with 38 tests.  
Decision: Phase 13 passes gate; milestones remain progress-focused and avoid guaranteed outcome copy.  
Next: P14-001 Profile + Settings under today's yellow auto-continue approval.

Date: 2026-06-28  
Phase: Phase 14  
Task: P14-001  
What changed: Added localized Profile + Settings screen, observable settings state, strategy/currency preferences, notification preference toggles, and local-first privacy copy.  
Verification: `swift test` passed with 38 tests.  
Decision: Phase 14 passes gate; settings remain local-only and persist through existing preferences store.  
Next: P15-001 Local Notifications under today's yellow auto-continue approval.

Date: 2026-06-28  
Phase: Phase 15  
Task: P15-001  
What changed: Added local notification planner, reminder request model, UserNotifications adapter, notification localization keys, and planner tests for disabled/enabled/inactive-debt behavior.  
Verification: `swift test` passed with 41 tests.  
Decision: Phase 15 passes gate; scheduling is local-only and testable without system permission dependency.  
Next: P16-001 CSV Export under today's yellow auto-continue approval.

Date: 2026-06-28  
Phase: Phase 16  
Task: P16-001  
What changed: Added local CSV export builder for debts and payment history, stable ordering, ISO dates, CSV field escaping, and export tests.  
Verification: `swift test` passed with 44 tests.  
Decision: Phase 16 passes gate; export is local string generation and does not introduce external sync.  
Next: P17-001 Privacy, Disclaimer, and Polish under today's yellow auto-continue approval.

Date: 2026-06-28  
Phase: Phase 17  
Task: P17-001  
What changed: Added explicit Profile links and detail sheets for privacy details and planning disclaimer, with localized copy and shell instantiation coverage.  
Verification: `swift test` passed with 44 tests.  
Decision: Phase 17 passes gate; privacy/disclaimer copy is explicit and local-first.  
Next: P18-001 final v1.0 release review requires explicit human approval because it is red.

Date: 2026-06-29  
Phase: Ad hoc app-target setup  
Task: ADHOC-XCODE-APP-TARGET  
What changed: Added an XcodeGen `project.yml`, generated `DebtFlow.xcodeproj`, added the iOS `@main` app target entry point, and documented how to open/run the app.  
Verification: `swift test` passed with 44 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: App target setup passes gate; keep existing package tests and local-only architecture intact.  
Next: Run the app visually in Xcode on a local simulator; P18 remains red and requires explicit approval.

Date: 2026-06-29  
Phase: Phase 18  
Task: P18-001  
What changed: Completed final v1.0 release readiness review, final report, release eval, and harness closure records.  
Verification: `swift test` passed with 44 tests; generic iOS Simulator `xcodebuild` passed.  
Decision: Phase 18 passes review gate for local development readiness; external distribution remains a separate decision.  
Next: Review final report and run visual/device verification from Xcode on a healthy simulator.

Date: 2026-06-29  
Phase: Phase 19  
Task: P19-001  
What changed: Created v1.0 user guide, v1.0 postmortem, v1.1 scope proposal, v1.1 context pack, and Phase 19 work-board/roadmap/status updates.  
Verification: Planning quality gate documented; no app feature implementation performed; `swift test` passed with 50 tests; generic iOS Simulator Xcode build passed.  
Decision: Phase 19 planning passes gate; v1.1 implementation remains queued and gated.  
Next: Start P19-002 manual simulator walkthrough and screenshot pack only after Phase 19 closure.

Date: 2026-06-29  
Phase: v1.1 local polish  
Task: V1.1-020  
What changed: Added a branded launch screen, time-aware Dashboard greeting, working Dashboard "View plan" navigation, and Plan strategy explanation/focus copy. Recorded multi-currency as a separate planning task instead of changing calculations prematurely.  
Verification: `swift test` passed with 51 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-020 passes Manager gate; multi-currency remains queued for V1.1-019 design before implementation.  
Next: Simulator visual review, then choose either V1.1-019 multi-currency planning or Phase 20 Monthly Review.

Date: 2026-06-29  
Phase: v1.1 planning  
Task: V1.1-019  
What changed: Created the multi-currency planning model proposal covering per-debt currency, base currency, manual exchange rates, missing-rate states, aggregation behavior, safety copy, migration defaults, and implementation sequencing.  
Verification: Documentation review completed; no app calculation code changed.  
Decision: V1.1-019 passes Manager gate as proposal-only work.  
Next: Start Phase 20 Monthly Review context pack, or create a separate gated multi-currency implementation task from the proposal.

Date: 2026-06-29  
Phase: Phase 20 planning  
Task: V1.1-005  
What changed: Defined the Monthly Review user flow, including Dashboard/Plan entry points, cash-flow review, payment confirmation, balance updates, plan generation, summary, save boundaries, empty states, and supportive copy rules.  
Verification: Documentation review completed; no app implementation code changed.  
Decision: V1.1-005 passes Manager gate as flow-definition work.  
Next: V1.1-006 Monthly Review architecture design.

Date: 2026-06-29  
Phase: Phase 20 architecture  
Task: V1.1-006  
What changed: Designed Monthly Review model, store, service, ViewModel, AppState integration, navigation entry, Dashboard recent activity, duplicate-payment prevention, and test plan.  
Verification: Architecture review completed; no app implementation code changed.  
Decision: V1.1-006 passes Manager gate.  
Next: V1.1-007 Monthly Review models/viewmodels/services implementation with tests.

Date: 2026-06-29  
Phase: Phase 20 implementation  
Task: V1.1-007  
What changed: Added Monthly Review models, local JSON store, service, ViewModel, AppState integration, Xcode project updates, and non-UI tests.  
Verification: `swift test` passed with 59 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-007 passes Manager gate.  
Next: V1.1-008 Monthly Review UI implementation and localization.

Date: 2026-06-29  
Phase: Phase 20 implementation  
Task: V1.1-008  
What changed: Added Monthly Review SwiftUI sheet, Dashboard/Plan entry points, localized English and Simplified Chinese copy, Dashboard recent review activity, and shell instantiation coverage.  
Verification: `swift test` passed with 59 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-008 passes Manager gate.  
Next: V1.1-009 Quick Payment Recording.

Date: 2026-06-29  
Phase: Phase 21 implementation  
Task: V1.1-009  
What changed: Added payment status model/service, status badge UI, Quick Payment sheet, Plan Quick Pay entry point, localized copy, shell coverage, and status tests.  
Verification: `swift test` passed with 62 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-009 passes Manager gate.  
Next: V1.1-010 Plan Assumptions UI.

Date: 2026-06-29  
Phase: Phase 22 implementation  
Task: V1.1-010  
What changed: Added display-only Plan Assumptions card with available payment, minimum due, extra payment, strategy, planned debts, projected months, and estimate disclaimer.  
Verification: `swift test` passed with 62 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-010 passes gate; no planner algorithm changes.  
Next: V1.1-011 Scenario Comparison service.

Date: 2026-06-29  
Phase: Phase 23 implementation  
Task: V1.1-011  
What changed: Added Scenario Comparison result model and service for current, conservative, aggressive, and custom scenarios, plus domain tests.  
Verification: `swift test` passed with 66 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-011 passes Manager gate.  
Next: V1.1-012 Scenario Comparison UI.

Date: 2026-06-29  
Phase: Phase 23 implementation  
Task: V1.1-012  
What changed: Added Scenario Comparison SwiftUI sheet, Plan Compare action, localized copy, shell coverage, and estimate disclaimer.  
Verification: `swift test` passed with 66 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-012 passes Manager gate.  
Next: V1.1-013 JSON Backup Export.

Date: 2026-06-29  
Phase: Phase 24 implementation  
Task: V1.1-013  
What changed: Added local JSON backup model/exporter/file writer, Profile backup ShareLink, sensitive-data warning copy, and backup export tests.  
Verification: `swift test` passed with 68 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-013 passes Manager gate; restore/overwrite remains unimplemented.  
Next: V1.1-014 JSON Restore Proposal only.

Date: 2026-06-29  
Phase: Phase 24 proposal  
Task: V1.1-014  
What changed: Created JSON Restore proposal with preview flow, validation rules, destructive overwrite confirmation copy, store write strategy, and required implementation tests.  
Verification: Documentation review completed; no restore implementation added.  
Decision: V1.1-014 passes as proposal-only red task.  
Next: V1.1-015 localization terminology memory.

Date: 2026-06-29  
Phase: Phase 25 localization  
Task: V1.1-015  
What changed: Created localization terminology memory for core product terms, v1.1 features, strategy terms, and tone rules.  
Verification: Documentation review completed.  
Decision: V1.1-015 passes.  
Next: V1.1-016 Chinese UX copy review.

Date: 2026-06-29  
Phase: Phase 25 localization  
Task: V1.1-016  
What changed: Reviewed Simplified Chinese UX copy against terminology memory and documented findings.  
Verification: Documentation review completed; no sensitive copy changed.  
Decision: V1.1-016 passes.  
Next: V1.1-017 v1.1 regression gate.

Date: 2026-06-29  
Phase: Phase 26 regression  
Task: V1.1-017  
What changed: Ran v1.1 regression gate covering tests, build, product safety, data safety, localization, and residual risks.  
Verification: `swift test` passed with 68 tests; `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed.  
Decision: V1.1-017 passes.  
Next: V1.1-018 final v1.1 release report.

Date: 2026-06-29  
Phase: Phase 26 final report  
Task: V1.1-018  
What changed: Created final v1.1 report summarizing completed scope, verification, product boundaries, data safety, localization, and residual risks.  
Verification: Report review completed; latest regression gate passed with 68 tests and Xcode build.  
Decision: v1.1 passes local development readiness; external release remains unapproved.  
Next: Manual simulator walkthrough and screenshot-backed user guide update.

Date: 2026-06-29  
Phase: Post-v1.1 QA  
Task: P19-002  
What changed: Ran a partial iPhone 17 iOS 26.5 simulator walkthrough and captured screenshots for onboarding, Dashboard, Dashboard-to-Plan navigation, Plan strategy explanation, and Monthly Review through completion.  
Verification: Xcode build succeeded; app installed/launched on simulator; 10 screenshots captured under `/tmp/debtflow-screenshots/v1_1_walkthrough`.  
Decision: Partial pass. Keep P19-002 open because Quick Payment, Scenario Comparison, Backup Export, and full-tab coverage are still missing.  
Next: Use GUI click access or a dedicated UI screenshot harness to complete remaining screenshots.

Date: 2026-06-29  
Phase: Post-v1.1 QA  
Task: P19-002  
What changed: Added a repeatable Xcode UI screenshot harness and completed the v1.1 simulator screenshot pack with 16 screenshots.  
Verification: `xcodebuild test -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'platform=iOS Simulator,id=9A37B991-51F1-40DF-8F1F-7CFDB42B79FB' -derivedDataPath /tmp/DebtFlowUITestDerivedData -only-testing:DebtFlowUITests/DebtFlowScreenshotUITests/testV11ScreenshotWalkthrough -quiet` passed; `swift test` passed with 68 tests.  
Decision: P19-002 passes and is complete for simulator screenshot coverage.  
Next: P19-003 illustrated user guide update.

Date: 2026-06-29  
Phase: Post-v1.1 documentation  
Task: P19-003  
What changed: Created `Harness/reports/v1_1_user_guide.md` and copied 16 persistent screenshots into `Harness/assets/v1_1_screenshots`.  
Verification: Documentation review completed; screenshot paths exist.  
Decision: P19-003 passes and is complete.  
Next: P19-004 localization and Dynamic Type visual audit.

Date: 2026-06-29  
Phase: Post-v1.1 QA  
Task: P19-004  
What changed: Completed localization and Dynamic Type audit, added configurable English/zh-Hans UI screenshot harness behavior, fixed Monthly Review bottom navigation accessibility, and saved iPhone SE English accessibility-large audit screenshots.  
Verification: `swift test` passed with 68 tests; iPhone SE English accessibility-large UI screenshot walkthrough passed with 16 screenshots.  
Decision: P19-004 passes with a tracked Dashboard compact-layout follow-up for `Start review`.  
Next: P19-030 notification delivery verification.

Date: 2026-06-30  
Phase: Post-v1.1 QA  
Task: P19-030  
What changed: Added a testable notification delivery boundary, verified cleanup/authorization/scheduling behavior with injected tests, and ran simulator build/install/launch sanity.  
Verification: `swift test` passed with 71 tests; generic iOS Simulator build passed; iPhone 17 simulator build/install/launch passed for `com.local.DebtFlow`.  
Decision: P19-030 passes for local/simulator verification; keep physical-device banner delivery as a beta checklist item.  
Next: P19-020 persistence strategy evaluation.

Date: 2026-06-30  
Phase: Post-v1.1 architecture  
Task: P19-020  
What changed: Completed persistence strategy evaluation comparing Codable JSON and SwiftData, with migration risks and next-step schema versioning recommendation.  
Verification: Documentation review; latest `swift test` remains 71 tests passing from P19-030.  
Decision: Stay on Codable JSON for v1.1/internal beta hardening; do not migrate to SwiftData until schema versioning, backups, recovery, and migration tests exist.  
Next: P19-040 beta feedback capture template or P19-021 persistence schema versioning.

Date: 2026-06-30  
Phase: Post-v1.1 product learning  
Task: P19-040  
What changed: Created a structured beta feedback capture template with screen taxonomy, feedback type, severity, risk, task mapping rules, triage queue, and manager checklist.  
Verification: Documentation review completed.  
Decision: P19-040 passes and is complete.  
Next: P19-005 internal beta release checklist or P19-021 persistence schema versioning.

Date: 2026-06-30  
Phase: Post-v1.1 release readiness  
Task: P19-005  
What changed: Created internal beta release checklist covering signing, bundle ID, app icon, metadata, privacy, screenshots, tester setup, QA gates, blockers, and approval record.  
Verification: Checklist review completed; Apple official TestFlight/product page/privacy/app icon references consulted.  
Decision: P19-005 passes as checklist-only work; no upload, TestFlight distribution, App Review submission, or external release performed.  
Next: P19-021 persistence schema versioning or a separate approval-gated release-track blocker resolution task.

Date: 2026-06-30  
Phase: Internal beta release preflight  
Task: Internal beta preflight  
What changed: Updated version/build configuration to `1.1 (2)`, regenerated Xcode project, and created a local Release archive.  
Verification: `swift test` passed with 71 tests; generic iOS Simulator build passed; Release archive passed and reports version `1.1`, build `2`.  
Decision: Local archive path is healthy; upload remains blocked by bundle ID, App Icon, URLs/privacy metadata, and explicit upload approval.  
Next: Human owner provides release identity/assets and confirms whether to proceed to internal TestFlight upload.

Date: 2026-06-30  
Phase: Internal beta release preflight  
Task: Internal beta identity/assets  
What changed: Set bundle ID to `com.stevenchen.DebtFlow`, added a temporary internal beta App Icon asset, generated draft support/privacy HTML pages, regenerated the Xcode project, and verified Release archive.  
Verification: `swift test` passed with 71 tests; generic iOS Simulator build passed; Release archive passed and reports bundle ID `com.stevenchen.DebtFlow`, version `1.1`, build `2`, with App Icon assets compiled.  
Decision: Local archive is ready for the selected bundle ID. Upload remains blocked until support/privacy pages are live and explicit upload approval is given.  
Next: Deploy support/privacy pages and decide whether to approve internal TestFlight upload.

Date: 2026-06-30  
Phase: Internal beta release preflight  
Task: No-domain internal beta adjustment  
What changed: Deferred paid-domain support/privacy URLs, added internal TestFlight metadata draft, and added a local debugging export options plist for non-upload IPA export.  
Verification: Documentation review; Apple official App Store Connect references checked for internal testers and privacy URL requirements; local IPA export succeeded at `/tmp/DebtFlowInternalBetaExport/DebtFlow.ipa`.  
Decision: Continue internal beta preparation without buying a domain. Use free hosting if App Store Connect requires public privacy/support URLs.  
Next: Decide whether to approve internal TestFlight upload or continue with local IPA/device testing.

Date: 2026-06-30  
Phase: Internal beta release preflight  
Task: GitHub Pages privacy/support setup  
What changed: Prepared GitHub Pages files under `/docs` for the support and privacy URLs needed by App Store Connect metadata.  
Verification: Documentation/static file review; planned URLs are `https://stevencreal.github.io/DebtFlow/privacy/` and `https://stevencreal.github.io/DebtFlow/support/` once GitHub Pages is enabled from `/docs`.  
Decision: Use GitHub Pages instead of a paid domain.  
Next: Enable GitHub Pages in the GitHub repository settings and verify both URLs.

Date: 2026-06-30  
Phase: Internal beta release preflight  
Task: GitHub Pages verification  
What changed: Verified GitHub Pages privacy and support URLs are live.  
Verification: `curl -L -I https://stevencreal.github.io/DebtFlow/privacy/` returned HTTP 200; `curl -L -I https://stevencreal.github.io/DebtFlow/support/` returned HTTP 200; page titles match DebtFlow Privacy Policy and DebtFlow Support.  
Decision: Privacy/support URL blocker is resolved for internal beta metadata.  
Next: Decide whether to approve internal TestFlight upload.

Date: 2026-06-30
Phase: Internal beta release preflight
Task: Internal TestFlight upload attempt
What changed: Created App Store Connect upload export options and attempted an internal-only TestFlight upload after explicit approval.
Verification: `xcodebuild -exportArchive` reached App Store Connect authentication and failed with `No Accounts with App Store Connect Access`.
Decision: Upload is blocked by App Store Connect provider/account access, not app code. No upload, distribution, tester invitation, or App Review submission occurred.
Next: Provide an ASC-capable Xcode account or ASC API key credentials before retrying upload.

Date: 2026-06-30
Phase: Local beta release path
Task: Local beta decision
What changed: Parked TestFlight upload and documented the local beta path after confirming Apple Developer Program/App Store Connect access is paid/provider-gated.
Verification: Local IPA exists at `/tmp/DebtFlowInternalBetaExport/DebtFlow.ipa`; Xcode project and archive remain available.
Decision: Proceed locally first through Xcode simulator/device testing.
Next: Run local beta smoke checklist.
