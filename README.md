# DebtFlow

DebtFlow is a local-first native iOS debt repayment planner. It helps users plan realistic monthly debt payments, choose a repayment strategy, track progress, and understand projected payoff timing.

Current phase: Phase 18 complete. The v1.0 harness implementation is ready for local Xcode simulator review; external distribution is a separate release track.

## Open The App

Open the generated Xcode project:

```bash
open DebtFlow.xcodeproj
```

In Xcode, select the `DebtFlow` scheme, choose an iPhone simulator, then press Run.

The project file is generated from `project.yml` with XcodeGen. If the project needs to be regenerated:

```bash
xcodegen generate
```

Package-level tests can still be run with:

```bash
swift test
```
