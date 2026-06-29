# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-013 JSON Backup Export.
3. Add user-triggered local JSON backup export only; no restore overwrite yet.
4. Keep V1.1-014 restore proposal as red/proposal-only unless a separate destructive implementation plan is approved.
5. Include privacy copy warning that backup files may contain sensitive local financial data.
6. Run `swift test` and Xcode build after each implementation task.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
