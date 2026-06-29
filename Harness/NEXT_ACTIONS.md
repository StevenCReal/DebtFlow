# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-007 Monthly Review models/viewmodels/services implementation.
3. Add `MonthlyReview` model, local store, `MonthlyReviewService`, `MonthlyReviewViewModel`, and non-UI tests.
4. Keep Monthly Review UI for V1.1-008 after logic tests pass.
5. Add localized English and Simplified Chinese copy during UI implementation.
6. Verify duplicate-payment prevention before wiring user-facing payment confirmation.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
