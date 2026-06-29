# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-012 Scenario Comparison UI.
3. Reuse `ScenarioComparisonService` outputs; do not calculate scenario logic in SwiftUI.
4. Add localized English and Simplified Chinese estimate/safety copy.
5. Keep Backup/Restore work for V1.1-013/V1.1-014 after scenario UI.
6. Run `swift test` and Xcode build after each implementation task.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
