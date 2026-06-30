# Next Actions

1. Resolve App Store Connect upload access: sign into Xcode with an ASC-capable Apple ID, add the current Apple ID to App Store Connect, or provide ASC API key credentials.
2. Use the UI screenshot harness as the repeatable capture path for future guide and localization updates.
3. Keep one physical-device notification banner smoke test in the beta checklist.
4. Keep external release/TestFlight/App Store approval separate.
5. Keep destructive restore implementation blocked until a separate implementation gate.
6. Keep multi-currency implementation as a separate gated future task.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Do not migrate to SwiftData until explicit schema versioning, backup, recovery, and migration tests exist.
11. Use `Harness/reports/v1_1_beta_feedback_template.md` for tester feedback capture.
12. Use `Harness/reports/v1_1_internal_beta_release_checklist.md` before any TestFlight/App Store action.
13. Review `Harness/reports/v1_1_internal_beta_preflight.md`; local archive is ready as `1.1 (2)` with bundle ID `com.stevenchen.DebtFlow`.
14. Review `Harness/reports/v1_1_testflight_upload_attempt.md`; upload attempt is blocked by App Store Connect provider access, not app code.
