import Foundation
import Testing
@testable import DebtFlow

@Suite("RepaymentPlanner")
struct RepaymentPlannerTests {
    private let startDate = Date(timeIntervalSince1970: 1_704_067_200) // 2024-01-01

    @Test
    func availableForDebtPaymentCalculation() {
        let cashFlow = CashFlow(
            monthlyIncome: 10_500,
            fixedExpenses: 2_800,
            variableExpenses: 700,
            emergencyReserveContribution: 500
        )

        #expect(cashFlow.availableForDebtPayment == 6_500)
    }

    @Test
    func totalMinimumDueUsesActiveDebtsOnly() {
        let debts = [
            makeDebt(name: "A", minimumPayment: 100),
            makeDebt(name: "B", minimumPayment: 200),
            makeDebt(name: "Inactive", minimumPayment: 900, isActive: false)
        ]

        #expect(RepaymentPlanner.totalMinimumDue(for: debts) == 300)
    }

    @Test
    func underfundedPlanDetection() {
        let plan = RepaymentPlanner.createPlan(
            debts: SampleData.debts,
            cashFlow: CashFlow(monthlyIncome: 1_000, fixedExpenses: 100, variableExpenses: 0, emergencyReserveContribution: 0),
            strategy: .avalanche,
            startDate: startDate
        )

        #expect(plan.underfunded)
        #expect(plan.availableToPay == 900)
        #expect(plan.minimumDue == 1_650)
    }

    @Test
    func avalanchePrioritizesHighestAPR() {
        let debts = [
            makeDebt(name: "Low", balance: 5_000, apr: 5, minimumPayment: 100),
            makeDebt(name: "High", balance: 5_000, apr: 20, minimumPayment: 100)
        ]

        let plan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: fundedCashFlow(available: 500),
            strategy: .avalanche,
            startDate: startDate
        )

        let high = recommendation(named: "High", in: plan)
        let low = recommendation(named: "Low", in: plan)
        #expect(high.extraPayment == 300)
        #expect(low.extraPayment == 0)
    }

    @Test
    func snowballPrioritizesSmallestBalance() {
        let debts = [
            makeDebt(name: "Large", balance: 9_000, apr: 20, minimumPayment: 100),
            makeDebt(name: "Small", balance: 1_000, apr: 5, minimumPayment: 100)
        ]

        let plan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: fundedCashFlow(available: 500),
            strategy: .snowball,
            startDate: startDate
        )

        let small = recommendation(named: "Small", in: plan)
        let large = recommendation(named: "Large", in: plan)
        #expect(small.extraPayment == 300)
        #expect(large.extraPayment == 0)
    }

    @Test
    func customPriorityUsesLowestPriorityNumber() {
        let debts = [
            makeDebt(name: "Second", apr: 25, minimumPayment: 100, priority: 2),
            makeDebt(name: "First", apr: 5, minimumPayment: 100, priority: 1)
        ]

        let plan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: fundedCashFlow(available: 500),
            strategy: .customPriority,
            startDate: startDate
        )

        let first = recommendation(named: "First", in: plan)
        let second = recommendation(named: "Second", in: plan)
        #expect(first.extraPayment == 300)
        #expect(second.extraPayment == 0)
    }

    @Test
    func payoffSimulationReturnsPositiveMonthCount() {
        let plan = RepaymentPlanner.createPlan(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate
        )

        #expect(plan.projectedPayoffMonths > 0)
    }

    @Test
    func payoffSimulationTerminatesWithinSixHundredMonths() {
        let plan = RepaymentPlanner.createPlan(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate
        )

        #expect(plan.projectedPayoffMonths <= RepaymentPlanner.maxSimulationMonths)
        #expect(plan.paidOffWithinLimit)
    }

    @Test
    func recommendationsNeverBelowMinimumWhenFunded() {
        let plan = RepaymentPlanner.createPlan(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate
        )

        for recommendation in plan.recommendations {
            #expect(recommendation.recommendedPayment >= recommendation.minimumPayment)
        }
    }

    @Test
    func inactiveDebtsIgnored() {
        let active = makeDebt(name: "Active", minimumPayment: 100)
        let inactive = makeDebt(name: "Inactive", minimumPayment: 1_000, isActive: false)

        let plan = RepaymentPlanner.createPlan(
            debts: [active, inactive],
            cashFlow: fundedCashFlow(available: 200),
            strategy: .avalanche,
            startDate: startDate
        )

        #expect(plan.minimumDue == 100)
        #expect(plan.recommendations.count == 1)
        #expect(plan.recommendations.first?.debtName == "Active")
    }

    @Test
    func projectedPayoffDateGenerated() {
        let plan = RepaymentPlanner.createPlan(
            debts: [makeDebt(balance: 100, apr: 0, minimumPayment: 25)],
            cashFlow: fundedCashFlow(available: 50),
            strategy: .avalanche,
            startDate: startDate,
            calendar: SampleData.calendar
        )

        #expect(plan.projectedPayoffDate != nil)
        #expect(plan.projectedPayoffMonths == 2)
    }

    @Test
    func extraPaymentAdjustmentChangesPayoffMonths() {
        let base = RepaymentPlanner.createPlan(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate
        )
        let accelerated = RepaymentPlanner.createPlan(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            extraMonthlyPaymentAdjustment: 1_000,
            startDate: startDate
        )

        #expect(accelerated.projectedPayoffMonths < base.projectedPayoffMonths)
    }

    @Test
    func zeroAPRDebtGeneratesNoInterest() {
        let plan = RepaymentPlanner.createPlan(
            debts: [makeDebt(balance: 1_000, apr: 0, minimumPayment: 100)],
            cashFlow: fundedCashFlow(available: 250),
            strategy: .avalanche,
            startDate: startDate
        )

        #expect(plan.estimatedInterest == 0)
    }

    @Test
    func allocationDoesNotCreateNegativeBalances() {
        let plan = RepaymentPlanner.createPlan(
            debts: [makeDebt(balance: 100, apr: 0, minimumPayment: 25)],
            cashFlow: fundedCashFlow(available: 1_000),
            strategy: .avalanche,
            startDate: startDate
        )

        #expect(plan.projectedPayoffMonths == 1)
        #expect(plan.estimatedInterest == 0)
        #expect(plan.paidOffWithinLimit)
    }

    private func recommendation(named name: String, in plan: RepaymentPlan) -> PaymentRecommendation {
        plan.recommendations.first { $0.debtName == name }!
    }

    private func fundedCashFlow(available: Double) -> CashFlow {
        CashFlow(
            monthlyIncome: available,
            fixedExpenses: 0,
            variableExpenses: 0,
            emergencyReserveContribution: 0
        )
    }

    private func makeDebt(
        name: String = "Debt",
        balance: Double = 1_000,
        originalBalance: Double = 1_000,
        apr: Double = 10,
        minimumPayment: Double = 100,
        priority: Int? = nil,
        isActive: Bool = true
    ) -> Debt {
        Debt(
            name: name,
            type: .creditCard,
            balance: balance,
            originalBalance: originalBalance,
            apr: apr,
            minimumPayment: minimumPayment,
            dueDay: 1,
            priority: priority,
            isActive: isActive,
            createdAt: startDate,
            updatedAt: startDate
        )
    }
}
