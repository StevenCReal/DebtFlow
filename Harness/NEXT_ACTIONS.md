# Next Actions

1. Finish P19-002 by capturing missing Quick Payment, Scenario Comparison, Backup Export, and full-tab screenshots.
2. Choose the capture path: grant GUI click access for manual Simulator operation, or add a dedicated UI screenshot harness.
3. Update the user guide with v1.1 screenshots and concise operation hints after the screenshot pack is complete.
4. Keep external release/TestFlight/App Store approval separate.
5. Keep destructive restore implementation blocked until a separate implementation gate.
6. Keep multi-currency implementation as a separate gated future task.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
