# Manager Review

Task ID: ADHOC-XCODE-APP-TARGET  
Risk: Yellow  
Decision: Proceed because the user explicitly requested app-target creation and the work stays within existing local-first app scope.  
Plan: Add a generated Xcode project via XcodeGen, create a thin iOS `@main` entry point, reuse existing SwiftUI sources/resources, and verify with package tests plus Xcode app build.  
Risks: Generated project configuration must not bypass existing package tests or introduce prohibited services. Local simulator visual verification may be blocked by the user's CoreSimulator mismatch.  
Gate requirements: `swift test` passes and generic iOS Simulator app build passes.  
Human approval: User requested creation on 2026-06-29.
