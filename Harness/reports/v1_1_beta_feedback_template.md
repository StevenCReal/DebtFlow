# v1.1 Beta Feedback Capture Template

Date: 2026-06-30
Task: P19-040
Purpose: Capture internal beta walkthrough feedback in a structured way that maps each issue to screen, severity, risk, and follow-up task.

## How To Use

Use one entry per distinct issue, confusion point, or feature request. Do not combine unrelated feedback into one row. If the tester reports sensitive financial details, summarize the pattern without copying exact personal data.

Recommended workflow:

1. Ask the tester to complete the walkthrough using `Harness/reports/v1_1_user_guide.md`.
2. Capture feedback immediately after each screen or workflow.
3. Assign severity based on user impact, not implementation difficulty.
4. Assign risk based on what could be affected if the feedback becomes a task.
5. Link each accepted item to an existing task or create a new proposed task ID.

## Feedback Entry

```markdown
### Feedback ID
BF-YYYYMMDD-001

Date:
Tester:
Device:
iOS version:
App build/commit:
Language:
Dynamic Type size:

Screen/workflow:
Feedback type:
Severity:
Risk:
Status:
Mapped task:

What happened:

Expected behavior:

Actual behavior:

Steps to reproduce:
1.
2.
3.

Screenshot/video:

Data safety notes:

Product safety notes:

Manager triage decision:

Next action:
```

## Screen / Workflow Taxonomy

Use these values for `Screen/workflow` so feedback can be grouped reliably:

| Value | Examples |
|---|---|
| Onboarding | First launch, introduction screens, completion |
| Dashboard | Greeting, summary cards, progress, Monthly Review card |
| Accounts | Add/edit/archive/delete debt, paid-off state |
| Cash Flow | Income, expenses, reserve, available payment |
| Plan | Strategy picker, assumptions, recommendations, Plan Actions |
| Simulation | Extra payment slider, strategy changes, saved scenario |
| Quick Payment | Quick pay sheet, suggested payment, status badges |
| Monthly Review | Cash-flow step, payments step, balances step, summary |
| Scenario Comparison | Current/conservative/aggressive/custom comparison |
| Milestones | Current milestone, completed/locked states |
| Profile | Settings, currency, notifications, export, privacy/disclaimer |
| Backup Export | JSON backup creation/share behavior |
| CSV Export | Debt/payment CSV share behavior |
| Localization | English/zh-Hans terminology, wrapping, tone |
| Accessibility | Dynamic Type, VoiceOver, hit targets, contrast |
| Notifications | Permission, scheduling, cleanup, delivered banners |
| Persistence | Data retained, data lost, backup/restore, migration |
| Release/Install | Build, launch, signing, TestFlight/App Store |

## Feedback Type

| Type | Definition |
|---|---|
| Bug | Something behaves incorrectly or crashes. |
| Confusion | Tester can proceed but does not understand meaning or next step. |
| Missing expectation | Tester expected a common control/state that is absent. |
| Copy/tone | Wording is unclear, alarming, too vague, or not localized well. |
| Accessibility | Text, interaction, or assistive technology issue. |
| Performance | Launch, scroll, save, or interaction feels slow. |
| Data safety | Possible data loss, overwrite, incorrect calculation, or privacy issue. |
| Feature request | New capability beyond current v1.1 scope. |

## Severity

| Severity | Meaning | Response |
|---|---|---|
| S0 Critical | Data loss, incorrect financial total, crash blocking core use, privacy leak. | Stop release path; create red/yellow fix task immediately. |
| S1 High | Core workflow blocked or user likely makes a wrong decision. | Fix before beta expansion. |
| S2 Medium | Workflow works but is confusing, fragile, or hard to complete. | Triage into next polish batch. |
| S3 Low | Minor copy, layout, or preference issue. | Batch with related polish. |
| S4 Idea | Useful suggestion but not a defect. | Add to backlog only if aligned with product boundary. |

## Risk

| Risk | Use when |
|---|---|
| Green | Documentation, copy clarification, non-sensitive template/checklist work. |
| Yellow | User-facing UI, local persistence, calculations, notifications, localization, or accessibility. |
| Red | Destructive data changes, restore/import overwrite, external distribution, privacy/store claims, migration affecting real user data. |

## Task Mapping Rules

| Feedback pattern | Map to |
|---|---|
| Dashboard layout, CTA confusion, strategy explanation | New `P19-04x` polish task or existing Dashboard clarity follow-up |
| Dynamic Type or compact layout | P19-004 follow-up |
| Notification permission/delivery | P19-030 follow-up |
| Persistence versioning/migration | P19-021 |
| Restore/import/reset | Red-gated restore/import task; do not auto-implement |
| Multi-currency calculation | Gated task from `v1_1_multi_currency_planning_model.md` |
| TestFlight/App Store/signing | P19-005 or release-track task |
| Usage guide confusion | P19-003 guide update |
| New product feature outside v1.1 | Product learning backlog; requires scope review |

## Triage Queue

Copy accepted items here after review.

| Feedback ID | Screen/workflow | Severity | Risk | Status | Mapped task | Decision |
|---|---|---|---|---|---|---|
| BF-YYYYMMDD-001 | Dashboard | S2 Medium | Yellow | proposed | TBD | Example row |

## Status Values

| Status | Meaning |
|---|---|
| new | Captured but not reviewed. |
| needs reproduction | Needs steps, screenshot, or a second pass. |
| accepted | Valid and should become a task or doc update. |
| duplicate | Already tracked elsewhere. |
| rejected | Out of scope, unsafe, or not aligned. |
| resolved | Fix/doc update complete and verified. |

## Manager Review Checklist

- Does the feedback include screen/workflow, severity, and risk?
- Is any personal financial data redacted?
- Is the mapped task clear and scoped?
- Does the item require human approval because it is red-risk?
- Does the item conflict with local-first boundaries?
- Does the item require screenshots or a simulator/device reproduction pass?

## Local-First Boundary Reminder

Do not turn beta feedback directly into bank sync, cloud accounts, credit scoring, loan recommendations, credit repair claims, user-facing AI advice, or external distribution work. Those remain out of scope unless separately approved.
