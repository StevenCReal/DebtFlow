# Architecture Decisions

2026-06-28: Use a Swift Package for Phase 1 model/service code and tests.

Context: No Xcode app target existed yet, and Phase 1 needed runnable domain tests.  
Decision: Add `Package.swift` that exposes root `Models/` and `Services/` as the `DebtFlow` library and root `Tests/` as the test target.  
Follow-up: Add an Xcode app target in a later app-shell phase.

2026-06-28: Use Codable JSON stores for Phase 2 persistence.

Context: The iOS app target and SwiftData container do not exist yet, but v1 requires local persistence and tests.  
Decision: Add local JSON stores with injectable directories for debts, cash flow, payments, and user preferences.  
Follow-up: Revisit SwiftData integration after app target creation; destructive deletion and migrations require separate review.

2026-06-28: Use testable pure Swift ViewModels before SwiftUI screens.

Context: Phase 3 needed app state coordination while UI phases have not started.  
Decision: Add `@MainActor` ViewModel classes that call services and stores without owning business algorithms or persistence mechanics.  
Follow-up: Wire these ViewModels into SwiftUI screens during app shell and feature phases.

2026-06-28: Add package-compiled SwiftUI app shell before Xcode project.

Context: The user wanted to understand when visible pages would exist, and Phase 5 required app entry/root navigation.  
Decision: Add `DebtFlowApp`, `RootTabView`, tab enum, and localized placeholder screens inside the Swift Package so the shell compiles and is testable now.  
Follow-up: Create an installable Xcode app project or target when device/run verification becomes necessary.

2026-06-28: Keep onboarding completion in memory for Phase 6.

Context: Onboarding needed to become the first user-facing flow, but persistence of completion state was not explicitly required in Phase 6.  
Decision: Add `AppRootView` with in-memory onboarding completion state and defer persistent completion tracking.  
Follow-up: Persist onboarding completion when app-wide state/preferences are integrated.

2026-06-28: Replace Dashboard placeholder only, leaving other tabs staged.

Context: Phase 7 targeted Dashboard and later phases own Plan, Accounts, Milestones, and Profile.  
Decision: `RootTabView` routes Dashboard to `DashboardView` while other tabs remain placeholders.  
Follow-up: Replace each remaining placeholder only during its assigned phase.

2026-06-28: Route Accounts tab to real Accounts flow.

Context: Phase 8 targeted Accounts + Debt CRUD.  
Decision: `RootTabView` routes Accounts to `AccountsView`; Plan, Milestones, and Profile remain placeholders.  
Follow-up: Replace remaining placeholders in their assigned phases.

2026-06-28: Surface Cash Flow editing from Dashboard.

Context: Cash Flow is not one of the five root tabs, and the specification allows sheets for editing cash flow.  
Decision: Add `CashFlowView` as a Dashboard-launched sheet while keeping calculation in `CashFlow`.  
Follow-up: Revisit shared app state when an app container is introduced.

2026-06-28: Route Plan tab to real Plan view without changing planner assumptions.

Context: Phase 10 targeted Plan + Strategy UI.  
Decision: Add `PlanView` that uses `PlanViewModel` and existing `RepaymentPlanner` outputs.  
Follow-up: Wire simulation and payment recording actions in their assigned phases.

2026-06-28: Launch Simulation as a Plan sheet using existing planner assumptions.

Context: Phase 11 needed scenario controls without introducing a new financial model or persistence surface.  
Decision: Add `SimulationView` as a Plan-launched sheet and extend `SimulationViewModel` to recalculate with payment, reserve, and strategy adjustments through `RepaymentPlanner`.  
Follow-up: Payment recording remains assigned to the Payment Tracking phase.

2026-06-28: Record payments through a Plan sheet and update local balances.

Context: Phase 12 needed payment tracking without a shared app container or backend.  
Decision: Add `PaymentEntryView` and `PaymentRecordingViewModel` to save payments through `PaymentStoring`, update matching debt balances through `DebtStoring`, and mark debts inactive when fully paid.  
Follow-up: Reconcile this local sheet state with a shared app-wide container when the installable app target is introduced.

2026-06-28: Route Milestones tab to a progress-focused SwiftUI screen.

Context: Phase 13 needed to replace the placeholder while dynamic milestone generation is not yet specified.  
Decision: Add `MilestonesView` using `MilestonesViewModel` and existing milestone timeline data, with localized progress and current-focus framing.  
Follow-up: Derive milestone state from real payment history when app-wide state is introduced.

2026-06-28: Route Profile tab to local-first settings.

Context: Phase 14 needed settings and privacy framing without introducing account/cloud behavior.  
Decision: Add `ProfileView` using observable `SettingsViewModel`, persisted user preferences, local reminder toggles, and local-first privacy copy.  
Follow-up: Implement actual local notification scheduling in the notifications phase.

2026-06-28: Separate notification planning from system scheduling.

Context: Phase 15 needed local notifications while unit tests cannot depend on OS permission prompts.  
Decision: Add a pure Swift `LocalNotificationPlanner` that produces request models and a `UserNotificationsLocalScheduler` adapter for system scheduling.  
Follow-up: Wire permission requests and scheduler invocation from the app target when it exists.

2026-06-28: Implement CSV export as local string generation.

Context: Phase 16 needed data export before app-target share sheet integration exists.  
Decision: Add `CSVExporter` functions that generate debt and payment CSV strings with stable ordering, ISO dates, and RFC-style escaping.  
Follow-up: Add file writing/share sheet integration after the installable app target exists.

2026-06-28: Surface privacy and disclaimer details from Profile.

Context: Phase 17 needed explicit, reviewable privacy/disclaimer surfaces before final release review.  
Decision: Add Profile legal links that open local-only privacy details and planning disclaimer sheets.  
Follow-up: Include these surfaces in final release audit and future device visual verification.

2026-06-29: Generate an installable Xcode app project with XcodeGen.

Context: The user wanted to open and run the app, but the repository only had Swift Package sources and no installable Xcode project.  
Decision: Add `project.yml`, generate `DebtFlow.xcodeproj`, and add a thin iOS `@main` entry point in `AppTarget` that launches the existing `AppRootView`.  
Follow-up: Run visual simulator verification from Xcode and keep `project.yml` as the source of truth for regenerating the project.

2026-06-29: Close v1.0 harness as local-development ready, not externally distributed.

Context: Phase 18 reviewed completed implementation, SwiftPM tests, and generic iOS Simulator Xcode build.  
Decision: Mark v1.0 harness implementation complete with residual risks documented around visual simulator verification, SwiftData evaluation, and external distribution/signing.  
Follow-up: Treat TestFlight/App Store release, concrete simulator walkthrough, and persistence migration as separate post-v1 decisions.
