# Architecture Decisions

2026-06-28: Use a Swift Package for Phase 1 model/service code and tests.

Context: No Xcode app target existed yet, and Phase 1 needed runnable domain tests.  
Decision: Add `Package.swift` that exposes root `Models/` and `Services/` as the `DebtFlow` library and root `Tests/` as the test target.  
Follow-up: Add an Xcode app target in a later app-shell phase.

2026-06-28: Use Codable JSON stores for Phase 2 persistence.

Context: The iOS app target and SwiftData container do not exist yet, but v1 requires local persistence and tests.  
Decision: Add local JSON stores with injectable directories for debts, cash flow, payments, and user preferences.  
Follow-up: Revisit SwiftData integration after app target creation; destructive deletion and migrations require separate review.
