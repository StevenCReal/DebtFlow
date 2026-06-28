# Work Board

| Task ID | Title | Owner agent | Risk | Status | Dependencies | Acceptance criteria | Verification command | Expected tokens | Max tokens | Human approval |
|---|---|---|---|---|---|---|---|---:|---:|---|
| P0-001 | Create harness, Manager, RAG, memory, LLMOps, policies, and progress files | Manager Agent | Green | done | none | Required Phase 0 files exist; no app UI/business logic added | `find Harness -type f | sort` | 4000 | 8000 | no |
| P1-001 | Create models, sample data, repayment planner, and planner tests | Domain Logic Agent | Yellow | done | P0-001 | Models and planner compile; required tests added | `swift test` | 12000 | 18000 | Manager review completed |
| P2-001 | Create local persistence layer and tests | Persistence Agent | Yellow | done | P1-001 | Local stores persist required entities; tests cover save/load | `swift test` | 16000 | 20000 | Manager review completed |
| P3-001 | Create ViewModels | iOS Architect Agent | Yellow | done | P1-001,P2-001 | ViewModels coordinate app state without view business logic | `swift test` | 12000 | 18000 | Manager review completed |
| P4-001 | Create design system and reusable components | UI Engineer Agent | Green | done | P3-001 | Components exist with reusable localized-string APIs and tests | `swift test` | 8000 | 10000 | no |
| P5-001 | Create app shell and navigation placeholders | iOS Architect Agent | Yellow | done | P4-001 | App entry/root tab structure compiles; no full feature screens yet | `swift test` | 12000 | 18000 | Manager review completed |
| P6-001 | Implement onboarding | Product Architect Agent / UI Engineer Agent | Yellow | done | P5-001 | Onboarding flow compiles with localized copy and tests | `swift test` | 14000 | 18000 | Manager review completed |
| P7-001 | Implement Dashboard | UI Engineer Agent / Product Architect Agent | Yellow | done | P6-001 | Dashboard uses real ViewModel data, localized copy, and design system | `swift test` | 16000 | 18000 | Manager review completed |
| P8-001 | Implement Accounts + Debt CRUD | UI Engineer Agent / Persistence Agent / iOS Architect Agent | Yellow | done | P7-001 | Accounts flow supports add/edit/archive/paid-off/permanent delete | `swift test` | 18000 | 22000 | Manager review completed; permanent delete approved |
| P9-001 | Implement Cash Flow | UI Engineer Agent / Persistence Agent / Domain Logic Agent | Yellow | done | P8-001 | Cash flow editing uses local state/persistence and updates available payment | `swift test` | 14000 | 18000 | Manager review completed |
| P10-001 | Implement Plan + Strategy | Domain Logic Agent / UI Engineer Agent / Product Architect Agent | Yellow | done | P9-001 | Plan screen shows recommendations, strategy switching, and underfunded state | `swift test` | 16000 | 18000 | Manager review completed |
| P11-001 | Implement Simulation | Domain Logic Agent / UI Engineer Agent / QA Eval Agent | Yellow | done | P10-001 | Simulation adjusts payment amount/strategy and shows projected differences | `swift test` | 16000 | 18000 | Manager review completed |
| P12-001 | Implement Payment Tracking | Persistence Agent / UI Engineer Agent / Domain Logic Agent | Yellow | todo | P11-001 | Payment flow records payments, updates history, and surfaces recent activity | TBD | 16000 | 20000 | Manager review first |
| P18-001 | Final v1.0 release review | Release Agent | Red | todo | all phases | Final report complete; release readiness reviewed | TBD | TBD | TBD | yes |
