import Foundation
import Testing
@testable import DebtFlow

@Suite("Monthly Review")
struct MonthlyReviewTests {
    private let reviewDate = Date(timeIntervalSince1970: 1_704_153_600) // 2024-01-02

    @Test
    func reviewPeriodCoversCalendarMonth() {
        let period = MonthlyReviewService.reviewPeriod(containing: reviewDate, calendar: SampleData.calendar)

        #expect(period.start == Date(timeIntervalSince1970: 1_704_067_200))
        #expect(period.end == Date(timeIntervalSince1970: 1_706_745_600))
    }

    @Test
    func existingPeriodPaymentDefaultsToAlreadyRecorded() {
        let debt = SampleData.debts[0]
        let period = MonthlyReviewService.reviewPeriod(containing: reviewDate, calendar: SampleData.calendar)
        let payment = Payment(debtId: debt.id, amount: 100, date: reviewDate, paymentType: .custom)

        let choices = MonthlyReviewService.defaultPaymentChoices(debts: [debt], payments: [payment], period: period)

        #expect(choices[debt.id] == .alreadyRecorded)
    }

    @Test
    func duplicateEquivalentPaymentsAreNotCreated() throws {
        let debt = SampleData.debts[0]
        let existing = Payment(debtId: debt.id, amount: debt.minimumPayment, date: reviewDate, paymentType: .minimum)

        let result = try MonthlyReviewService.completeReview(
            debts: [debt],
            cashFlow: SampleData.cashFlow,
            payments: [existing],
            selectedStrategy: .avalanche,
            paymentChoices: [debt.id: .minimum],
            balanceUpdates: [:],
            reviewDate: reviewDate,
            calendar: SampleData.calendar
        )

        #expect(result.review.summary.paymentsRecordedCount == 0)
        #expect(result.payments == [existing])
        #expect(result.debts.first?.balance == debt.balance)
    }

    @Test
    func negativeCashFlowFieldThrows() throws {
        let cashFlow = CashFlow(
            monthlyIncome: 1_000,
            fixedExpenses: -1,
            variableExpenses: 0,
            emergencyReserveContribution: 0
        )

        #expect(throws: MonthlyReviewValidationError.negativeCashFlowField) {
            try MonthlyReviewService.validateCashFlow(cashFlow)
        }
    }

    @Test
    func negativeBalanceUpdateThrows() {
        let debt = SampleData.debts[0]

        #expect(throws: MonthlyReviewValidationError.negativeBalance(debtID: debt.id)) {
            try MonthlyReviewService.completeReview(
                debts: [debt],
                cashFlow: SampleData.cashFlow,
                payments: [],
                selectedStrategy: .avalanche,
                paymentChoices: [:],
                balanceUpdates: [debt.id: -1],
                reviewDate: reviewDate,
                calendar: SampleData.calendar
            )
        }
    }

    @Test
    func balanceUpdateOverridesAutomaticPaymentBalanceReduction() throws {
        let debt = SampleData.debts[0]

        let result = try MonthlyReviewService.completeReview(
            debts: [debt],
            cashFlow: SampleData.cashFlow,
            payments: [],
            selectedStrategy: .avalanche,
            paymentChoices: [debt.id: .minimum],
            balanceUpdates: [debt.id: 17_900],
            reviewDate: reviewDate,
            calendar: SampleData.calendar
        )

        #expect(result.review.summary.paymentsRecordedCount == 1)
        #expect(result.review.summary.debtsUpdatedCount == 1)
        #expect(result.debts.first?.balance == 17_900)
        #expect(result.payments.first?.amount == debt.minimumPayment)
    }

    @MainActor
    @Test
    func viewModelCompletesReviewWithSummary() throws {
        let debt = SampleData.debts[0]
        let viewModel = MonthlyReviewViewModel(
            debts: [debt],
            cashFlow: SampleData.cashFlow,
            payments: [],
            selectedStrategy: .avalanche,
            reviewDate: reviewDate,
            calendar: SampleData.calendar
        )

        viewModel.setPaymentChoice(.minimum, for: debt.id)
        let result = try viewModel.complete(reviewDate: reviewDate, calendar: SampleData.calendar)

        #expect(result.review.summary.paymentsRecordedCount == 1)
        #expect(result.review.recordedPaymentIDs == result.payments.map(\.id))
        #expect(result.debts.first?.balance == debt.balance - debt.minimumPayment)
    }
}
