# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-008 Monthly Review UI implementation.
3. Add Dashboard and Plan entry points for Monthly Review.
4. Add Monthly Review SwiftUI screens using the tested `MonthlyReviewViewModel`.
5. Add localized English and Simplified Chinese copy during UI implementation.
6. Preserve duplicate-payment prevention by routing payment confirmation through `MonthlyReviewService`.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
