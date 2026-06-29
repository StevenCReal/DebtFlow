# Next Actions

1. Start P19-003 and update the user guide with the v1.1 UI screenshot pack.
2. Add concise operation hints for Dashboard, Plan strategies, Quick Payment, Scenario Comparison, Monthly Review, Accounts, Milestones, Profile, and Backup Export.
3. Keep the UI screenshot harness as the repeatable capture path for future guide updates.
4. Keep external release/TestFlight/App Store approval separate.
5. Keep destructive restore implementation blocked until a separate implementation gate.
6. Keep multi-currency implementation as a separate gated future task.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
