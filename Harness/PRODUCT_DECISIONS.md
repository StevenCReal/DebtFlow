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
