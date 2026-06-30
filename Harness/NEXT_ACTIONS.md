# Next Actions

1. Run local beta smoke testing through Xcode on simulator and, if available, a physical iPhone.
2. Use `Harness/reports/v1_1_local_beta_plan.md` as the local beta checklist.
3. Use the UI screenshot harness as the repeatable capture path for future guide and localization updates.
4. Keep one physical-device notification banner smoke test in the beta checklist.
5. Keep external release/TestFlight/App Store approval separate.
6. Keep destructive restore implementation blocked until a separate implementation gate.
7. Keep multi-currency implementation as a separate gated future task.
8. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
9. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
10. Keep TestFlight/App Store work gated behind paid/App Store Connect access and explicit shipping approval.
11. Do not migrate to SwiftData until explicit schema versioning, backup, recovery, and migration tests exist.
12. Use `Harness/reports/v1_1_beta_feedback_template.md` for tester feedback capture.
13. Use `Harness/reports/v1_1_internal_beta_release_checklist.md` before any TestFlight/App Store action.
14. Review `Harness/reports/v1_1_internal_beta_preflight.md`; local archive is ready as `1.1 (2)` with bundle ID `com.stevenchen.DebtFlow`.
15. Review `Harness/reports/v1_1_testflight_upload_attempt.md`; upload attempt is blocked by App Store Connect provider access, not app code.
