# AGENTS.md

## Project Purpose
DebtFlow is a local-first native iOS debt repayment planner. It helps users estimate realistic monthly payments, compare repayment strategies, track progress, and review milestones.

## v1.0 Scope
Onboarding, debt accounts, cash flow, repayment planning, payoff simulation, payment tracking, milestones, local persistence, local notifications, settings, CSV export, privacy/disclaimer screens, English and Simplified Chinese localization, and the agent harness.

## Product Boundaries
Do not add backend services, authentication, bank sync, credit scoring, loan recommendations, credit repair claims, or in-app AI chat unless explicitly approved. LLMOps is development-only and never user-facing.

## Architecture Rules
Use SwiftUI with local persistence. Keep business logic outside SwiftUI views. Keep repayment logic in `Services`, app state in `ViewModels` or persistence, persistence in `Persistence`, and sample data centralized in `Services/SampleData.swift`.

## UI Design Rules
Use a calm premium finance style: soft purple gradient identity, warm off-white background, deep navy text, purple primary accent, coral highlights, mint progress accents, readable numbers, rounded cards, gentle shadows, and supportive language.

## Safety and Product Language Rules
Use estimated, projected, planning-purpose language. Never present outcomes as guaranteed financial advice. Avoid shame, fear, predatory language, loan recommendations, and credit repair claims.

## Testing Rules
Every non-trivial calculation needs tests. Repayment logic must be covered by XCTest. Do not remove calculation tests without replacement.

## Persistence Rules
Prefer SwiftData when available; otherwise use Codable JSON. Persist debts, cash flow, payments, and user preferences locally. Data deletion behavior that may delete real user data is red risk.

## Localization Rules
No hard-coded user-facing strings in SwiftUI views. Support English and Simplified Chinese. Use localization resources and locale-aware currency/date formatting.

## Harness Workflow Rules
Execution mode is Tier 2 Task Queue Auto-Execution. Green tasks may auto-execute. Yellow tasks require Manager review and may require human approval. Red tasks require explicit human approval.

## RAG and Memory Rules
Before any task, retrieve relevant context and create or update a context pack. Append retrieval to `Harness/rag/RETRIEVAL_LOG.md`. Prefer distilled memory files over long logs.

## LLMOps Logging Rules
After every task or phase, update evals, gate result, token log, run log, progress log, project status, next actions, work board, and Manager review.

## Manager Agent Rules
The Manager Agent owns priority, risk classification, context retrieval, assignment, review, gates, stop conditions, and compact reports. It must not operate as uncontrolled code generation.

## Subagent Rules
Subagents follow their role files, retrieve required context, keep outputs compact, and escalate on unclear risk, product scope changes, privacy/safety issues, or red tasks.

## Autonomous Execution Rules
Execute only green tasks automatically. Yellow tasks need an execution plan and Manager review. Red tasks stop and wait for human approval.

## Human Review Protocol
Record human requests in `Harness/HUMAN_REVIEW.md` and feedback in `Harness/FEEDBACK_LOG.md`. Record product decisions in `Harness/PRODUCT_DECISIONS.md`.

## Token Optimization Rules
Retrieve only relevant files, avoid large pastebacks, prefer patches and summaries, do not regenerate unchanged files, and stop when token usage exceeds limits.

## What Not To Do
Do not implement prohibited features, skip RAG, skip tests for calculations, hard-code user-facing strings, rewrite unrelated files, or continue past stop conditions.
