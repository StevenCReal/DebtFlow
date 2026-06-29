# DebtFlow v1.1 Multi-Currency Planning Model

Date: 2026-06-29  
Task ID: V1.1-019  
Status: Proposal only  
Implementation status: Not implemented  

## Problem

Users may hold debts in more than one currency, such as CNY and HKD at the same time. DebtFlow v1.0 currently treats every `Double` amount as the same currency and applies one global `UserPreferences.currencyCode` only when formatting values. That is safe for single-currency use, but unsafe for mixed-currency planning.

The core risk is false precision. Adding CNY balances and HKD balances directly would make Dashboard totals, Plan recommendations, progress percentages, estimated interest, and CSV exports misleading.

## Product Decision

DebtFlow should support multi-currency planning as a local-first, manual-assumption feature:

- Each debt has its own currency.
- Cash flow has one base planning currency.
- Aggregated totals and repayment plans are shown in the base planning currency.
- Exchange rates are manually entered by the user and stored locally.
- The app does not fetch live exchange rates in v1.1.
- All converted values are labeled as planning estimates.

## Data Model Proposal

Add a small currency domain model rather than scattering string fields through views.

```swift
public struct CurrencyAmount: Codable, Equatable, Sendable {
    public var amount: Double
    public var currencyCode: String
}

public struct ExchangeRate: Identifiable, Codable, Equatable, Sendable {
    public var id: String { "\(fromCurrencyCode)-\(toCurrencyCode)" }
    public var fromCurrencyCode: String
    public var toCurrencyCode: String
    public var rate: Double
    public var updatedAt: Date
}

public struct CurrencySettings: Codable, Equatable, Sendable {
    public var baseCurrencyCode: String
    public var exchangeRates: [ExchangeRate]
}
```

Extend existing models:

| Model | Proposed field | Notes |
|---|---|---|
| `Debt` | `currencyCode: String` | Defaults to current global preference during migration. |
| `CashFlow` | `currencyCode: String` | Represents income/expense planning currency. Usually equals base currency. |
| `Payment` | `currencyCode: String` | Defaults to the debt currency for debt-specific payments. |
| `UserPreferences` | Replace display-only meaning with base planning currency, or add `currencySettings`. | Keep backwards compatibility with existing `currencyCode`. |

Recommended v1.1 path: add fields while keeping `UserPreferences.currencyCode` as the base planning currency to minimize migration blast radius.

## Conversion Rules

Use a dedicated `CurrencyConversionService`:

```swift
public enum CurrencyConversionService {
    public static func convert(
        _ amount: Double,
        from sourceCurrency: String,
        to targetCurrency: String,
        rates: [ExchangeRate]
    ) throws -> Double
}
```

Rules:

1. If source and target currency match, return the original amount.
2. If a direct rate exists, multiply by the direct rate.
3. If an inverse rate exists, divide by the inverse rate.
4. If no rate exists, return a typed error and require UI to explain the missing assumption.
5. Reject zero, negative, infinite, or NaN rates.
6. Round only for display. Keep calculations in `Double` until formatted.

## Planner Rules

The existing `RepaymentPlanner` must not sum mixed-currency raw amounts. Before planning:

1. Convert every active debt balance, original balance, and minimum payment into base currency.
2. Convert cash-flow available payment into base currency if cash flow is not already in base currency.
3. Run the existing planner on converted base-currency debt snapshots.
4. Return recommendations in both base currency for total comparison and debt currency for actionable payment guidance.

Recommended future output shape:

```swift
public struct MultiCurrencyPaymentRecommendation: Equatable, Sendable {
    public var debtId: UUID
    public var debtName: String
    public var debtCurrencyCode: String
    public var recommendedPaymentInDebtCurrency: Double
    public var recommendedPaymentInBaseCurrency: Double
    public var minimumPaymentInDebtCurrency: Double
    public var minimumPaymentInBaseCurrency: Double
    public var extraPaymentInDebtCurrency: Double
    public var extraPaymentInBaseCurrency: Double
    public var reason: String
}
```

Do not show a payoff timeline when required exchange rates are missing. Show a setup state instead.

## Aggregation Rules by Screen

| Screen | Rule |
|---|---|
| Dashboard | Show total debt in base currency with "estimated from exchange rates" copy when any debt differs from base currency. |
| Accounts | Show each debt in its own currency. Show base-currency portfolio total only if all needed exchange rates exist. |
| Cash Flow | Show income/expenses in cash-flow currency. If different from base currency, require an exchange rate before planning. |
| Plan | Recommendations should show debt-currency amount first, base-currency estimate second. |
| Simulation | Run only when conversion coverage is complete. Mark results as estimate based on saved rates. |
| Payments | Payment entry defaults to debt currency. Payment history shows original payment currency. |
| Milestones | Progress percentage should use base-currency converted original and remaining balances, with estimate copy. |
| CSV export | Include currency columns and exchange-rate metadata. Never export converted totals without source currency columns. |

## Missing Rate Behavior

If any active debt or cash-flow currency needs a missing exchange rate:

- Dashboard should hide or soften portfolio totals that require conversion.
- Plan and Simulation should show a setup prompt instead of a recommendation.
- Accounts can still show per-debt local-currency values.
- CSV export should still export source values and mark converted fields as unavailable.

Suggested copy:

- English: "Add an exchange rate to estimate this plan in your base currency."
- Simplified Chinese: "添加汇率后，DebtFlow 才能用你的基准货币估算这个计划。"

## Safety Copy

Use clear planning language:

- "Exchange rates are saved locally and used only for estimates."
- "DebtFlow does not fetch live exchange rates."
- "Actual payment amounts may differ from bank or card statements."
- "Review the currency shown before recording a payment."

Avoid:

- Guaranteed savings claims.
- Investment/FX advice.
- Language suggesting live or official rates.

## Migration Strategy

For existing local JSON data:

1. Add optional decoding defaults for new currency fields.
2. Default debt, cash flow, and payment currency to `UserPreferences.currencyCode`.
3. Persist the new fields on next save.
4. Do not rewrite every local file eagerly on first launch.
5. Add tests for legacy JSON without currency fields.

This is a yellow data-safety change. If restore/import or destructive reset becomes involved, escalate to red.

## Test Requirements

Before implementation is accepted:

- Conversion direct rate test.
- Conversion inverse rate test.
- Missing-rate error test.
- Invalid-rate rejection test.
- Legacy decode defaults test.
- Planner refuses mixed-currency inputs without required rates.
- Planner preserves single-currency behavior.
- Recommendation returns debt-currency and base-currency amounts.
- CSV export includes currency columns.

## Implementation Sequence

1. Add currency fields with backwards-compatible decoding.
2. Add `CurrencyConversionService` and tests.
3. Add converted planning input mapper and tests.
4. Extend planner output for debt-currency and base-currency recommendations.
5. Add Profile settings for base currency and exchange-rate management.
6. Update Accounts/Cash Flow/Plan/Simulation/Milestones display states.
7. Update CSV export.
8. Run full regression and manual simulator review.

## Gate Decision

V1.1-019 passes as a planning task. Implementation should proceed only as a new yellow task with focused tests and no live external FX dependency.
