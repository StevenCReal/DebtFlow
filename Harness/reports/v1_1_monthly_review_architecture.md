# DebtFlow v1.1 Monthly Review Architecture

Date: 2026-06-29  
Task ID: V1.1-006  
Status: Architecture proposal  
Implementation status: Not implemented

## Decision Summary

Monthly Review should add a small persisted `MonthlyReview` record and a focused service/view-model layer. The flow should reuse existing `Debt`, `CashFlow`, `Payment`, `RepaymentPlanner`, and `AppStateViewModel` patterns.

Do not store Monthly Review state in `UserPreferences`. Preferences are settings; review completion is user activity.

## Proposed Files

| File | Purpose |
|---|---|
| `Models/MonthlyReview.swift` or existing model file section | `MonthlyReview`, `MonthlyReviewPaymentChoice`, `MonthlyReviewBalanceUpdate`, `MonthlyReviewSummary` |
| `Services/MonthlyReviewService.swift` | Period selection, draft validation, duplicate-payment checks, summary generation |
| `ViewModels/MonthlyReviewViewModel.swift` or `AppViewModels.swift` section | Review draft state and step actions |
| `Persistence/LocalStores.swift` | `MonthlyReviewStoring` protocol and `MonthlyReviewStore` |
| `Views/MonthlyReview/*` | Start, cash-flow, payments, balances, summary UI |
| `Tests/MonthlyReviewTests.swift` | Service/view-model tests |

## Data Model Proposal

```swift
public struct MonthlyReview: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var periodStart: Date
    public var periodEnd: Date
    public var completedAt: Date
    public var cashFlowSnapshot: CashFlow
    public var recordedPaymentIDs: [UUID]
    public var updatedDebtIDs: [UUID]
    public var selectedStrategy: RepaymentStrategy
    public var summary: MonthlyReviewSummary
}

public struct MonthlyReviewSummary: Codable, Equatable, Sendable {
    public var paymentsRecordedCount: Int
    public var paymentsRecordedTotal: Double
    public var debtsUpdatedCount: Int
    public var availableToPay: Double
    public var minimumDue: Double
    public var extraToPay: Double
    public var projectedPayoffMonths: Int
    public var focusDebtName: String?
}
```

Draft-only types can stay non-persisted inside the view model:

```swift
public enum MonthlyReviewPaymentChoice: Equatable, Sendable {
    case recommended
    case minimum
    case custom(Double)
    case notPaidYet
    case alreadyRecorded
}
```

## Persistence Boundary

Add:

```swift
public protocol MonthlyReviewStoring {
    func loadMonthlyReviews() throws -> [MonthlyReview]
    func saveMonthlyReviews(_ reviews: [MonthlyReview]) throws
}
```

Store file: `monthly-reviews.json`.

`AppStateViewModel` should own `monthlyReviews` alongside debts, cash flow, payments, and preferences. Review completion can then update Dashboard recent activity without deriving from notes or preferences.

## Service Boundary

`MonthlyReviewService` should handle deterministic logic:

- Calculate current review period from calendar/date.
- Detect existing payments in period per debt.
- Build default payment choices.
- Validate non-negative cash-flow and balance inputs.
- Build new `Payment` records from explicit choices.
- Apply debt balance updates.
- Generate a `MonthlyReviewSummary` from the refreshed plan.
- Prevent duplicates by skipping `.alreadyRecorded` choices and by checking the period before creating new payment records.

SwiftUI views should not calculate review summaries or mutate arrays directly.

## Duplicate-Payment Strategy

Use two protections:

1. UI-level default: if a debt already has a payment in the review period, default to `.alreadyRecorded`.
2. Service-level guard: when building new payments, do not create a second payment for a debt if the selected choice is `.alreadyRecorded` or if an equivalent payment already exists in the review period.

Equivalence for v1.1:

- Same `debtId`.
- Date inside review period.
- Same amount within a cent tolerance.
- Same payment type.

This avoids needing to add `reviewId` to `Payment` in the first implementation. A future version can add `sourceReviewID` if review editing becomes richer.

## App State Integration

Add methods to `AppStateViewModel`:

- `saveMonthlyReviews(_ reviews: [MonthlyReview])`
- `completeMonthlyReview(result:)`

The completion method should persist:

- Updated cash flow.
- Updated debts.
- Updated payments.
- New monthly review record.

This keeps the multi-write operation in one app-state boundary. The first implementation can use sequential JSON saves; if one save fails, expose `lastErrorMessage` and avoid pretending the review completed.

## Navigation Integration

Recommended v1.1 UI shape:

- Dashboard shows a "Monthly Review" action card.
- Plan shows a secondary "Review this month" action.
- RootTabView owns a sheet presentation for Monthly Review, passing current `appState` data and completion closure.

This avoids adding a sixth tab and keeps the flow episodic.

## Dashboard Recent Activity

DashboardViewModel should receive `monthlyReviews` in a future implementation. Recent activity can show:

- Latest review completion date.
- Payments recorded count.
- Updated plan focus debt.

Fallback if no review exists:

- Continue showing payment-based recent activity only.

## Test Plan

Required V1.1-007 tests:

- Review period covers the expected calendar month.
- Existing period payment defaults to `.alreadyRecorded`.
- Duplicate equivalent payments are not created.
- Cash-flow validation rejects negative field inputs.
- Balance update validation rejects negative balances.
- Summary generation reflects refreshed plan values.
- Completion result includes updated debts, payments, cash flow, and one review record.
- Empty active-debt state does not create review payment actions.

## Implementation Order

1. Add Monthly Review models and store.
2. Add service logic and tests.
3. Add `MonthlyReviewViewModel` and tests.
4. Wire `AppStateViewModel` to load/save monthly reviews.
5. Implement UI flow.
6. Add Dashboard/Plan entry points.
7. Add localization.
8. Run `swift test` and iOS Simulator build.

## Gate Decision

V1.1-006 passes as architecture design. Implementation may begin in V1.1-007.
