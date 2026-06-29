# ADHOC-OPEN-APP Context Pack

Date: 2026-06-29

Retrieved files: `Package.swift`, root file listing, `Harness/rag/RETRIEVAL_LOG.md`, harness records mentioning app target status.

Relevant context: DebtFlow currently uses Swift Package Manager with sources in `App`, `Models`, `Services`, `Persistence`, `ViewModels`, and `Views`. `Package.swift` exposes a `DebtFlow` library and `DebtFlowTests` test target. Harness records repeatedly note that an installable Xcode app target/project has not been created yet.

User-facing answer: Open `/Users/stevenchen/Documents/DebtFlow/Package.swift` in Xcode to inspect code and run package tests. To run on iOS Simulator as an app, the next required step is creating an Xcode iOS app target/project that points at the existing package sources.
