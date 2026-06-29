import Foundation

public enum ScenarioComparisonService {
    public static func compare(
        debts: [Debt],
        cashFlow: CashFlow,
        strategy: RepaymentStrategy,
        customScenario: SimulationScenario? = nil,
        startDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [ScenarioComparisonResult] {
        let available = max(0, cashFlow.availableForDebtPayment)
        let adjustment = max(100, available * 0.10)
        let customScenario = customScenario ?? SimulationScenario(
            strategy: strategy,
            extraMonthlyPaymentAdjustment: adjustment,
            emergencyReserveContribution: cashFlow.emergencyReserveContribution
        )

        return [
            result(
                kind: .current,
                debts: debts,
                cashFlow: cashFlow,
                strategy: strategy,
                extraMonthlyPaymentAdjustment: 0,
                emergencyReserveContribution: cashFlow.emergencyReserveContribution,
                startDate: startDate,
                calendar: calendar
            ),
            result(
                kind: .conservative,
                debts: debts,
                cashFlow: cashFlow,
                strategy: strategy,
                extraMonthlyPaymentAdjustment: 0,
                emergencyReserveContribution: cashFlow.emergencyReserveContribution + adjustment,
                startDate: startDate,
                calendar: calendar
            ),
            result(
                kind: .aggressive,
                debts: debts,
                cashFlow: cashFlow,
                strategy: strategy,
                extraMonthlyPaymentAdjustment: adjustment,
                emergencyReserveContribution: cashFlow.emergencyReserveContribution,
                startDate: startDate,
                calendar: calendar
            ),
            result(
                kind: .custom,
                debts: debts,
                cashFlow: cashFlow,
                strategy: customScenario.strategy,
                extraMonthlyPaymentAdjustment: customScenario.extraMonthlyPaymentAdjustment,
                emergencyReserveContribution: customScenario.emergencyReserveContribution,
                startDate: startDate,
                calendar: calendar
            )
        ]
    }

    private static func result(
        kind: ScenarioComparisonKind,
        debts: [Debt],
        cashFlow: CashFlow,
        strategy: RepaymentStrategy,
        extraMonthlyPaymentAdjustment: Double,
        emergencyReserveContribution: Double,
        startDate: Date,
        calendar: Calendar
    ) -> ScenarioComparisonResult {
        let scenarioCashFlow = CashFlow(
            id: cashFlow.id,
            monthlyIncome: cashFlow.monthlyIncome,
            fixedExpenses: cashFlow.fixedExpenses,
            variableExpenses: cashFlow.variableExpenses,
            emergencyReserveContribution: max(0, emergencyReserveContribution),
            updatedAt: cashFlow.updatedAt
        )
        let plan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: scenarioCashFlow,
            strategy: strategy,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment,
            startDate: startDate,
            calendar: calendar
        )

        return ScenarioComparisonResult(
            kind: kind,
            plan: plan,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment,
            emergencyReserveContribution: scenarioCashFlow.emergencyReserveContribution
        )
    }
}
