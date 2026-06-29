# DebtFlow v1.1 Scope Proposal

Date: 2026-06-29  
Phase: Phase 19  
Task ID: P19-001  
Status: Proposal only  
Implementation status: Not started. No v1.1 app features implemented in Phase 19.

## v1.1 Goal

Make DebtFlow ready for a higher-confidence internal beta by improving verification depth, data durability, user guidance, and release preparation while preserving the local-first product boundary.

## Recommended v1.1 Theme

**Reliability and guided usability before expansion.**

DebtFlow v1.0 has the core app loop. v1.1 should avoid broad product expansion until the existing loop is easier to test, explain, and trust.

## Proposed Priority Tracks

### Track A: QA and Usability Hardening

Purpose: Turn the current simulator-ready app into a walkthrough-ready beta candidate.

Candidate tasks:

- P19-002: Complete manual simulator walkthrough checklist and capture screenshots for all major flows.
- P19-003: Add screenshot-backed user guide images for Accounts, Plan, Simulation, Payment Entry, Milestones, Profile export, privacy, and disclaimer.
- P19-004: Audit English and Simplified Chinese text for overflow on compact devices and larger Dynamic Type settings.
- P19-005: Validate destructive delete copy and confirmation flow in manual QA.
- P19-006: Add accessibility labels and traits where manual VoiceOver review finds gaps.

Risk: Yellow for user-facing polish and localization.  
Recommended first: yes.

### Track B: Distribution Readiness

Purpose: Prepare a separate TestFlight/App Store path without claiming external readiness prematurely.

Candidate tasks:

- P19-010: Define release track checklist for bundle id, signing, provisioning, app icon, screenshots, privacy details, and App Store metadata.
- P19-011: Create app icon and launch asset plan.
- P19-012: Prepare privacy questionnaire answers based on local-only data handling.
- P19-013: Decide whether TestFlight is in scope and record explicit human approval.

Risk: Red for external distribution approval and privacy/store claims.  
Recommended first: only after QA walkthrough.

### Track C: Persistence Durability

Purpose: Make local data safer before wider beta usage.

Candidate tasks:

- P19-020: Evaluate SwiftData migration versus staying with Codable JSON.
- P19-021: Add explicit local persistence versioning and migration strategy if Codable JSON remains.
- P19-022: Add export/import recovery planning, if approved.
- P19-023: Add backup/reset policy documentation without implementing destructive reset by default.

Risk: Yellow to red. Migrations, import/export recovery, and reset behavior may affect real user data.  
Recommended first: evaluate before implementing.

### Track D: Notification Verification

Purpose: Ensure reminders are trustworthy and respectful.

Candidate tasks:

- P19-030: Manually verify notification permission flow on simulator and real device if available.
- P19-031: Add a notification scheduling debug checklist for internal testers.
- P19-032: Confirm pending notification cleanup when switches are disabled.
- P19-033: Review notification copy for user comfort and non-annoying tone.

Risk: Yellow. Notification behavior can annoy users if poorly timed.  
Recommended first: after manual QA starts.

### Track E: Product Learning Backlog

Purpose: Learn from actual use before adding larger features.

Candidate tasks:

- P19-040: Create structured feedback template for beta walkthroughs.
- P19-041: Log confusion points by screen.
- P19-042: Rank requested features against local-first and safety boundaries.
- P19-043: Decide whether v1.1 includes any new product feature or remains hardening-only.

Risk: Green to yellow for documentation and triage.  
Recommended first: yes, alongside Track A.

## Explicitly Out Of Scope Until Approved

- Bank sync.
- Authentication or cloud accounts.
- Credit scoring.
- Loan offers or lender recommendations.
- Credit repair claims.
- User-facing AI chat.
- Automatic financial advice.
- External distribution approval.
- Data migrations affecting real user data without a migration plan.

## Proposed v1.1 Task Board

| Task ID | Title | Risk | Acceptance criteria |
|---|---|---|---|
| P19-001 | v1.0 postmortem and v1.1 planning | Green | Reports, roadmap, work board, next actions, token log, and planning gate complete |
| P19-002 | Manual simulator walkthrough and screenshot pack | Yellow | All major flows exercised; screenshots captured; issues logged |
| P19-003 | Complete illustrated user guide | Yellow | User guide includes screenshots for each major screen and workflow |
| P19-004 | Localization and Dynamic Type visual audit | Yellow | English/zh-Hans screens reviewed on compact and standard devices |
| P19-005 | Internal beta release checklist | Red | Signing, privacy, metadata, and approval requirements documented without shipping |
| P19-020 | Persistence strategy evaluation | Yellow | SwiftData vs Codable JSON recommendation written with migration risks |
| P19-030 | Notification delivery verification | Yellow | Permission, scheduling, and cleanup tested and documented |
| P19-040 | Beta feedback capture template | Green | Feedback template exists and maps feedback to screen/task/risk |

## Recommended Next Action

Start with P19-002 manual simulator walkthrough and screenshot pack. It gives the highest signal before any new implementation work and directly improves the user guide requested for v1.0.

## Planning Gate Result

Pass with constraints:

- Scope is planning-only.
- No v1.1 app features were implemented.
- Red tasks remain blocked until explicit human approval.
- Product safety boundaries remain unchanged.
