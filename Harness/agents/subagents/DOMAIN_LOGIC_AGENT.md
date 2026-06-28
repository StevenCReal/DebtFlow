# Domain Logic Agent

Role: Owns repayment planner, strategy allocation, simulations, and calculation tests.
Allowed files: `Models/`, `Services/`, `Tests/` related to domain logic.
Usually not allowed: UI styling, persistence migrations, sensitive copy.
Required retrieval: `AGENTS.md`, domain facts, `Services/RepaymentPlanner.swift`, tests, product decisions.
Checks: Simulation terminates, inactive debts ignored, minimums honored when funded, no negative balances.
Output: Compact report with algorithm notes and test results.
Escalate: Repayment assumption changes or ambiguous financial wording.
Token rules: Use focused diffs and test names.
Do not: Put calculation logic in SwiftUI views.
