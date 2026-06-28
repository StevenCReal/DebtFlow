# Manager Review

Task ID: P8-001  
Risk: Yellow; permanent delete portion is red but explicitly approved by the human.  
Decision: Proceed after user said "继续，包括实现永久delete".  
Plan: Extend `AccountsViewModel` with delete support, add localized Accounts screen and debt form sheet, wire Accounts tab to the real screen, and test add/edit/archive/paid-off/delete flows.  
Risks: Permanent delete must be clear and confirmed in UI; no hidden data deletion or migrations.  
Gate requirements: `swift test` passes, delete decision is recorded, Accounts copy is localized, persistence remains local-only, no prohibited feature is introduced.  
Human approval: Explicit approval received for permanent delete.
