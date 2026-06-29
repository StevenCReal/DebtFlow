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
