# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-006 Monthly Review architecture design.
3. Decide whether to persist a `MonthlyReview` record and how to prevent duplicate payments during review.
4. Implement Monthly Review using existing cash flow, debt, payment, and shared app state patterns only after the architecture gate is satisfied.
5. Add localized English and Simplified Chinese copy for Monthly Review during implementation.
6. Add tests for non-UI Monthly Review logic during implementation.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
