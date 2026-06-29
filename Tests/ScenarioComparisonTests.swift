import Foundation
import Testing
@testable import DebtFlow

@Suite("Scenario Comparison")
struct ScenarioComparisonTests {
    private let startDate = Date(timeIntervalSince1970: 1_704_067_200)

    @Test
    func comparisonReturnsFourCoreScenarios() {
        let results = ScenarioComparisonService.compare(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate,
            calendar: SampleData.calendar
        )

        #expect(results.map(\.kind) == [.current, .conservative, .aggressive, .custom])
        #expect(results.allSatisfy { $0.plan.projectedPayoffMonths > 0 })
    }

    @Test
    func aggressiveScenarioImprovesOrMatchesCurrentPayoffMonths() {
        let results = ScenarioComparisonService.compare(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate,
            calendar: SampleData.calendar
        )
        let current = result(.current, in: results)
        let aggressive = result(.aggressive, in: results)

        #expect(aggressive.extraMonthlyPaymentAdjustment > current.extraMonthlyPaymentAdjustment)
        #expect(aggressive.plan.projectedPayoffMonths <= current.plan.projectedPayoffMonths)
    }

    @Test
    func conservativeScenarioReducesAvailablePayment() {
        let results = ScenarioComparisonService.compare(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            startDate: startDate,
            calendar: SampleData.calendar
        )
        let current = result(.current, in: results)
        let conservative = result(.conservative, in: results)

        #expect(conservative.emergencyReserveContribution > current.emergencyReserveContribution)
        #expect(conservative.plan.availableToPay < current.plan.availableToPay)
    }

    @Test
    func customScenarioUsesProvidedInputs() {
        let custom = SimulationScenario(
            strategy: .snowball,
            extraMonthlyPaymentAdjustment: 500,
            emergencyReserveContribution: 300
        )
        let results = ScenarioComparisonService.compare(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche,
            customScenario: custom,
            startDate: startDate,
            calendar: SampleData.calendar
        )
        let customResult = result(.custom, in: results)

        #expect(customResult.extraMonthlyPaymentAdjustment == 500)
        #expect(customResult.emergencyReserveContribution == 300)
        #expect(customResult.plan.availableToPay == SampleData.cashFlow.availableForDebtPayment - 300 + 500)
    }

    private func result(_ kind: ScenarioComparisonKind, in results: [ScenarioComparisonResult]) -> ScenarioComparisonResult {
        results.first { $0.kind == kind }!
    }
}
