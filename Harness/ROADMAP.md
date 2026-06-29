# Roadmap

1. Phase 0: Harness, Manager, RAG, memory, LLMOps.
2. Phase 1: Models, sample data, repayment planner, tests.
3. Phase 2: Persistence.
4. Phase 3: ViewModels.
5. Phase 4: Design system and components.
6. Phase 5: App shell and navigation.
7. Phase 6-17: Product screens, localization, notifications, export, polish.
8. Phase 18: Final v1.0 review. Release approval is red.
9. Phase 19: v1.0 postmortem, user guide, and v1.1 planning. No new app features.
10. Phase 20: Monthly Review Flow.
11. Phase 21: Quick Payment Recording.
12. Phase 22: Plan Assumptions and Confidence.
13. Phase 23: Scenario Comparison.
14. Phase 24: Backup, Restore, and Import.
15. Phase 25: Localization and Copy Polish.
16. Phase 26: v1.1 Regression and Release Review.
17. V1.1-019: Multi-currency planning model proposal, completed as a prerequisite for any mixed-currency implementation.

## Proposed v1.1 Tracks

1. QA and usability hardening.
2. Illustrated user guide and screenshot pack.
3. Localization, Dynamic Type, and accessibility visual audit.
4. Distribution readiness planning, blocked until explicit approval.
5. Persistence strategy evaluation, including SwiftData versus Codable JSON.
6. Notification delivery verification.
7. Beta feedback capture and prioritization.
8. Multi-currency planning design and later gated implementation.

## Current Recommendation

Phase 19, V1.1-020 local polish, and V1.1-019 multi-currency planning are complete. The next implementation phase from the original roadmap is Phase 20 Monthly Review Flow with a Manager-reviewed execution plan. Multi-currency implementation should only begin as a separate gated task based on `Harness/reports/v1_1_multi_currency_planning_model.md`. Do not implement restore/overwrite, external distribution, bank sync, credit scoring, loan recommendations, backend/auth, subscriptions, or user-facing AI advisor features without the relevant gate.
