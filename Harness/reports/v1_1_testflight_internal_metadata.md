# v1.1 Internal TestFlight Metadata Draft

Date: 2026-06-30
Scope: Draft internal TestFlight metadata without requiring a paid domain. No upload or tester invitation has been performed.

## App Identity

| Field | Value |
|---|---|
| App name | DebtFlow |
| Bundle ID | `com.stevenchen.DebtFlow` |
| Version | `1.1` |
| Build | `2` |
| SKU suggestion | `debtflow-ios` |
| Primary language | English |
| Category | Finance |

## Internal TestFlight Group

| Field | Draft |
|---|---|
| Group name | DebtFlow Internal Beta |
| Test type | Internal testers only |
| Tester source | App Store Connect users on the developer team |
| Automatic distribution | Off for first build; manually add build after smoke review |

## What To Test

```text
Please test DebtFlow's local-first debt planning loop:

1. Complete onboarding.
2. Review Dashboard totals and progress.
3. Add, edit, archive, and delete sample debt accounts.
4. Update cash flow.
5. Compare Avalanche, Snowball, and Custom plan strategies.
6. Record a quick payment.
7. Complete a Monthly Review.
8. Open Scenario Comparison.
9. Review Milestones.
10. Export local CSV/JSON files from Profile.

Known beta boundaries:
- No bank sync or cloud account.
- No credit scoring or loan recommendations.
- No restore/import overwrite flow.
- Multi-currency planning is not implemented yet.
- Use sample or low-sensitivity data during early testing.
```

## Beta App Review Notes

Use only if a future external TestFlight review is requested.

```text
DebtFlow is a local-first debt payoff planner. It does not connect to bank accounts, does not provide credit scores, does not recommend loans, and does not upload user financial data to a server.

Core flows to review:
- Onboarding
- Dashboard
- Accounts and debt editing
- Cash-flow editing
- Plan strategy comparison
- Quick payment recording
- Monthly Review
- Scenario Comparison
- Local CSV/JSON export

No login is required. The app uses sample data on first launch. Local notifications are optional and generated on device.
```

## Privacy Notes

DebtFlow currently has no analytics SDK, ad SDK, tracking SDK, backend account, bank sync, or cloud storage. App Store Connect privacy answers should be completed from a final dependency/code audit before upload.

Privacy/support URLs use GitHub Pages because no paid domain is available:

- Privacy Policy URL: `https://stevencreal.github.io/DebtFlow/privacy/`
- Support URL: `https://stevencreal.github.io/DebtFlow/support/`

Publish from the repository's `/docs` folder in GitHub Pages settings. Do not submit external TestFlight or public App Store review until privacy/support URLs are live if App Store Connect requires them.

## Upload Boundary

This metadata is a draft. Upload/distribution still requires explicit human approval.
