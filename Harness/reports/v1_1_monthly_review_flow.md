# DebtFlow v1.1 Monthly Review Flow

Date: 2026-06-29  
Task ID: V1.1-005  
Status: Flow proposal  
Implementation status: Not implemented

## Purpose

Monthly Review turns DebtFlow from a one-time planner into a recurring local planning loop. The user reviews what changed this month, confirms payments, updates balances, and leaves with a refreshed plan for the next month.

## Primary Entry Points

1. Dashboard: primary card or action when the user opens the app near month end or after a long gap.
2. Plan: secondary action after viewing current recommendations.
3. Profile or Settings: future reminder configuration only, not the main entry.

## Flow Overview

1. Start Review
2. Review Cash Flow
3. Confirm Payments
4. Update Balances
5. Generate Next Plan
6. Review Summary
7. Return to Dashboard or Plan

## Step Details

### 1. Start Review

Goal: explain that the review is local, quick, and editable.

Inputs:
- Active debts.
- Current cash flow.
- Existing payments for the current review period.
- Selected repayment strategy.

Primary actions:
- Start review.
- Skip for now.

Empty states:
- If no active debt exists, show a debt-free or setup message instead of starting the review.
- If cash flow is missing, route to cash-flow setup as the first review step.

Copy boundary:
- Use "review", "update", and "plan" language.
- Avoid "failed", "behind", "bad", or "missed badly".

### 2. Review Cash Flow

Goal: let the user confirm or edit monthly income, fixed expenses, variable expenses, and emergency reserve contribution.

Inputs:
- `CashFlow.monthlyIncome`
- `CashFlow.fixedExpenses`
- `CashFlow.variableExpenses`
- `CashFlow.emergencyReserveContribution`

Mutation:
- Save updated `CashFlow` only when the user confirms the step.

Validation:
- Values cannot be negative.
- Available-for-debt-payment can be negative, but the UI should explain that the plan may be underfunded.

### 3. Confirm Payments

Goal: record what the user actually paid without creating accidental duplicates.

Inputs:
- Active debts.
- Existing payments in the review period.
- Current plan recommendations.

Suggested status choices per debt:
- Paid recommended amount.
- Paid minimum.
- Paid custom amount.
- Not paid yet.
- Already recorded.

Mutation:
- New `Payment` records should only be created after explicit confirmation.
- Existing payments should not be duplicated if the review is resumed.

Copy boundary:
- "Not paid yet" is acceptable.
- Avoid punitive labels or pressure language.

### 4. Update Balances

Goal: let the user update current balances from statements or personal records.

Inputs:
- Active debts and current stored balances.

Mutation:
- Save changed debt balances only when the user confirms the step.
- Do not auto-mark a debt paid off unless balance is explicitly set to zero and the user confirms the paid-off state.

Validation:
- Balances cannot be negative.
- Original balance should not be reduced automatically.
- APR, due day, and priority are not part of this step unless the user opens existing debt editing later.

### 5. Generate Next Plan

Goal: regenerate a plan from the confirmed cash flow, payments, balances, and selected strategy.

Inputs:
- Updated active debts.
- Updated cash flow.
- Selected strategy.

Output:
- Available for debt payment.
- Minimum due.
- Extra available.
- Projected payoff month/date.
- Current focus debt.
- Underfunded notice if needed.

Safety:
- All payoff outputs remain estimates.
- If future multi-currency implementation adds missing-rate states, Monthly Review should block plan generation until required rates are set.

### 6. Review Summary

Goal: close the loop with progress and next action.

Show:
- Payments recorded count and total.
- Debts updated count.
- Next recommended payment focus.
- Updated payoff projection.
- Gentle progress message.

Primary actions:
- View plan.
- Back to Dashboard.

Dashboard reflection:
- Recent activity should include "Monthly review completed" with date.

## Resume and Cancellation

V1.1 can keep the simplest safe behavior:

- If the user exits before confirming a step, unsaved edits are discarded.
- Confirmed steps remain saved because they use existing app state.
- A completed review should create one local review summary record if architecture chooses to add a `MonthlyReview` model.

## Data Dependencies

| Flow Area | Existing data | New data likely needed later |
|---|---|---|
| Start | debts, cash flow, payments, preferences | review period |
| Cash flow | `CashFlow` | none required |
| Payments | `Payment`, `Debt`, plan recommendations | review payment status |
| Balances | `Debt` | optional balance-change summary |
| Plan | `RepaymentPlanner`, strategy | none required |
| Summary | debts, payments, plan | `MonthlyReviewSummary` or persisted review record |

## Localization Requirements

All user-facing strings must be added to English and Simplified Chinese localization files during implementation.

Tone rules:

- Supportive and practical.
- Estimate-oriented.
- No shame, no scare tactics, no financial guarantees.

## Acceptance Handoff

V1.1-006 should decide:

- Whether to persist a `MonthlyReview` record.
- Whether the review is a sheet, navigation stack, or dedicated tab destination.
- How to prevent duplicate payment records during review resume.
- How Dashboard recent activity reads review completion.
- Which non-UI logic belongs in `MonthlyReviewService`.

## Gate Decision

V1.1-005 passes as a flow-definition task. No app code was changed.
