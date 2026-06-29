# DebtFlow v1.1 Risk Register

Date: 2026-06-29  
Phase: Phase 19 v1.1 planning  
Status: Active  

## Summary

DebtFlow v1.1 is a retention and reliability release. The main risk is expanding a stable local-first v1.0 app into new monthly workflows, import/export behavior, and scenario comparisons without weakening product safety, data safety, localization quality, or harness discipline.

## Risk Register

| ID | Area | Risk | Level | Mitigation | Gate |
|---|---|---|---|---|---|
| R1 | Monthly Review | New core flow may confuse users or duplicate existing Dashboard/Plan flows. | Yellow | Start with a guided review loop using existing cash flow, payment, and debt models; keep copy concise and supportive. | Manager review, UI walkthrough, tests for non-UI logic |
| R2 | Payment Recording | Quick actions may record wrong amounts or create duplicate payments. | Yellow | Keep actions explicit: minimum, recommended, custom, skip; add payment-status service tests. | Payment persistence regression tests |
| R3 | Plan Assumptions | Transparency UI may be read as guaranteed advice. | Green/Yellow | Use estimated/planning language and existing planner outputs only. No algorithm changes unless separately gated. | Product safety copy review |
| R4 | Scenario Comparison | Additional scenarios may imply certainty or alter repayment assumptions. | Yellow | Keep scenarios as comparisons from current inputs; test calculations; show assumptions and estimate disclaimer. | Domain logic tests and safety review |
| R5 | Backup Export | JSON backup may expose sensitive local financial data if shared carelessly. | Yellow | Explain local export behavior; do not auto-upload; use explicit user action. | Privacy/data safety review |
| R6 | Restore/Overwrite | Restore may overwrite or delete user data. | Red | Only create restore proposal unless explicit human approval allows destructive restore. Require preview and confirmation design. | Explicit human approval |
| R7 | CSV Import | Bad CSV import may create incorrect debts. | Yellow | Parse defensively, validate rows, show import preview, avoid overwriting existing data. | Parser tests and import preview review |
| R8 | Localization | English and Simplified Chinese terminology may drift across new flows. | Green/Yellow | Create `LOCALIZATION_TERMS.md`; require localized strings for all user-facing copy. | Localization regression gate |
| R9 | Notifications | Monthly review reminders may annoy users. | Yellow | Keep opt-in, local-only, and respectful; verify cleanup when disabled. | Notification behavior review |
| R10 | Distribution | TestFlight/App Store work may imply release approval. | Red | Treat distribution as separate release track requiring explicit approval. | Human release approval |
| R11 | Persistence Migration | SwiftData or schema changes may break local data. | Yellow/Red | Evaluate before implementation; add migration plan and backup strategy. | Data safety gate |
| R12 | Scope Creep | v1.1 may become a broad finance app. | Yellow | Follow brief: retention/reliability only; reject bank sync, credit scoring, loan recommendation, backend/auth, paywall, AI advisor. | Manager gate every task |
| R13 | Multi-Currency Planning | Users may hold debts in CNY, HKD, USD, or other currencies at the same time, but v1.0 assumes one global currency for all amounts. Incorrect aggregation would make plans misleading. | Yellow/Red | V1.1-019 proposal now defines per-debt currency, base currency, cash-flow currency, manual exchange rates, missing-rate states, migration defaults, and disclosure copy. Do not implement calculations without a separate gated task. | Product/data safety review; planner/conversion tests |

## Current Highest-Risk Items

1. Restore/overwrite behavior: red, proposal only until approved.
2. Distribution readiness: red, not part of automatic implementation.
3. Monthly Review: yellow, first implementation phase and must stay aligned to existing models.
4. Payment quick actions: yellow, must prevent accidental duplicate/wrong payment recording.
5. Multi-currency planning: yellow/red, must not be implemented as a display-only formatter change.

## Gate Decision

Stop after Phase 19 per the complete v1.1 brief. Proceed to Phase 20 only after user continuation and after creating a Manager execution plan for Monthly Review. Do not begin restore, distribution, or data migration implementation without explicit approval.
