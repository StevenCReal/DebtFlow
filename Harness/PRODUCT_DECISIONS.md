# Product Decisions

Date: 2026-06-28  
Decision: Start with Phase 0 harness before app implementation.  
Context: The attached specification requires Tier 2 task queue execution and forbids UI/business logic during Phase 0.  
Options considered: Start app immediately; create harness first.  
Final decision: Create harness first.  
Human approval status: Implied by request to follow the md prompt.  
Follow-up tasks: Review P1-001.

Date: 2026-06-28  
Decision: Permit permanent debt deletion in Accounts CRUD.  
Context: P8 includes debt CRUD and the user explicitly said "继续，包括实现永久delete". Data deletion behavior is red-risk under the harness policy.  
Options considered: Archive-only; archive plus explicit permanent delete.  
Final decision: Implement permanent delete with an explicit confirmation affordance and keep archive as the safer non-destructive alternative.  
Human approval status: Approved by user on 2026-06-28.  
Follow-up tasks: Implement and test delete in P8; keep migrations/reset behavior out of scope.

Date: 2026-06-29  
Decision: Start Phase 19 as planning-only after v1.0 completion.  
Context: User explicitly instructed "Start Phase 19 only: v1.0 Postmortem and v1.1 Planning" and said not to implement new app features yet.  
Options considered: Begin v1.1 implementation immediately; complete planning and documentation first.  
Final decision: Complete Phase 19 documentation, user guide, postmortem, scope proposal, and harness updates before any v1.1 implementation.  
Human approval status: Approved by user on 2026-06-29.  
Follow-up tasks: Start P19-002 manual simulator walkthrough and screenshot pack after Phase 19 closure.

Date: 2026-06-29  
Decision: Treat the complete v1.1 brief as the second-stage source of truth and stop after Phase 19.  
Context: User clarified that the earlier pasted v1.1 brief was incomplete and provided `/Users/stevenchen/Downloads/DebtFlow_iOS_v1_1_Development_Plan_and_Agent_Execution_Brief.md`. The complete brief says to begin with Phase 19 only and stop after Phase 19.  
Options considered: Continue the premature Phase 20 Monthly Review draft; realign to the complete brief and stop after Phase 19.  
Final decision: Realign harness records to the complete brief, remove premature Phase 20 implementation drafts, and wait for explicit continuation before Phase 20.  
Human approval status: Complete brief supplied by user on 2026-06-29.  
Follow-up tasks: When the user says continue, start Phase 20 Monthly Review with Manager review and context pack.

Date: 2026-06-29  
Decision: Treat multi-currency as a modeled planning feature, not a display-only formatter change.  
Context: User reported that CNY and HKD may be used at the same time. Existing app data has one global display currency and raw amount fields with no per-record currency.  
Options considered: Change only the displayed currency symbol; add per-debt currency with manual exchange-rate assumptions; add live exchange-rate fetching.  
Final decision: Use per-debt currency, one base planning currency, locally stored manual exchange rates, and estimate-only copy. Do not fetch live rates in v1.1.  
Human approval status: User approved continuing yellow/red tasks on 2026-06-29.  
Follow-up tasks: Create a separate gated implementation task if multi-currency is prioritized before Phase 20.
