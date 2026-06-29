# ADHOC-XCODE-APP-TARGET Context Pack

Date: 2026-06-29

Retrieved files: `Package.swift`, `App/DebtFlowApp.swift`, `App/AppRootView.swift`, `Views/RootTabView.swift`, tests, README, and harness status records.

Relevant context: DebtFlow already has SwiftUI app-shell sources and package tests. The missing piece was an installable Xcode app project/target. Product boundaries remain unchanged: local-first iOS app, no backend/auth/bank sync/user-facing AI. Persistence remains local Codable JSON.

Implementation decision: Add `project.yml` for XcodeGen, generate `DebtFlow.xcodeproj`, and add a thin `AppTarget/DebtFlowIOSApp.swift` `@main` entry point that launches `AppRootView`. Keep existing source folders and localization resources wired into the app target.

Verification: `swift test` passed with 44 tests. `xcodebuild -project DebtFlow.xcodeproj -scheme DebtFlow -destination 'generic/platform=iOS Simulator' build -quiet` passed. The command reported a CoreSimulator version mismatch on the local machine, so visual simulator verification remains a local environment follow-up.
