# Regression Checklist

## Build
- App builds.
- No missing files.
- No broken previews.

## Tests
- Repayment tests pass.
- Persistence tests pass if implemented.
- Localization resources valid.
- No calculation test removed without replacement.

## Architecture
- SwiftUI views contain no business logic.
- Repayment logic remains in Services.
- Persistence remains in Persistence layer.
- ViewModels coordinate state.
- Sample data centralized.
- No unwanted backend/auth/networking.

## Core Product
- Onboarding works.
- User can add/edit/delete/archive debts.
- User can edit cash flow.
- User can choose strategy.
- User can view plan.
- User can simulate scenarios.
- User can record payments.
- User can view milestones.
- User can enable/disable notifications.
- User can export CSV.
- Settings/disclaimer/privacy exist.

## UI
- Dashboard uses friendly purple gradient design.
- Plan uses supportive recommendation cards.
- Milestones uses vertical progress timeline.
- Text readable.
- Large numbers emphasized.
- App is not cold, punitive, or shame-based.

## Localization
- English supported.
- Simplified Chinese supported.
- Main tabs localized.
- Dashboard localized.
- Plan localized.
- Milestones localized.
- Settings/disclaimer/privacy/export/notifications localized.
- Chinese does not overflow badly.
- Numbers/dates/currency readable.

## Product Safety
- No loan recommendations.
- No credit repair claims.
- No guaranteed payoff promises.
- Disclaimer present.

## Multi-Agent Workflow
- Manager updated work board.
- Subagent output exists when assigned.
- Manager review exists.
- Blockers recorded.
- Red tasks did not execute without approval.

## RAG
- Context pack exists.
- Retrieval log updated.
- Retrieved files were relevant.
- Context confidence acceptable.

## LLMOps
- Token log updated.
- Eval report created.
- Gate result recorded.
- Project status updated.
- Codex run log updated.
