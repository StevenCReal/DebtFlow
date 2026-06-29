# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-017 v1.1 regression gate.
3. Run `swift test`.
4. Run generic iOS Simulator Xcode build.
5. Review completed v1.1 tasks and residual risks.
6. Keep destructive restore implementation blocked until a separate implementation gate.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
