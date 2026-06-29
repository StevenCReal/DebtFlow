# Next Actions

1. Review V1.1-020 in the simulator to confirm launch screen, greeting, Dashboard plan link, and strategy explanation copy.
2. Start V1.1-009 Quick Payment Recording.
3. Add payment status model/service before UI quick actions.
4. Wire quick payment actions through existing payment persistence and service-layer duplicate protections.
5. Add localized English and Simplified Chinese copy.
6. Preserve Monthly Review service routing; do not duplicate payment business logic in SwiftUI views.
7. If multi-currency implementation is prioritized, create a new gated task from `Harness/reports/v1_1_multi_currency_planning_model.md` before code changes.
8. Keep JSON restore/overwrite gated despite today's red-task approval; destructive behavior still needs an explicit implementation plan.
9. Keep TestFlight/App Store work gated behind release-track checklist and explicit shipping approval.
10. Capture missing screenshots for the usage guide during or after simulator review.
