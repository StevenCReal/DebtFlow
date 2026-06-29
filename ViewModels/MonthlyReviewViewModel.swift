import Foundation
import Observation

@Observable
@MainActor
public final class MonthlyReviewViewModel {
    public private(set) var debts: [Debt]
    public private(set) var payments: [Payment]
    public private(set) var selectedStrategy: RepaymentStrategy
    public private(set) var paymentChoices: [UUID: MonthlyReviewPaymentChoice]
    public var cashFlow: CashFlow
    public var balanceUpdates: [UUID: Double]
    public let period: DateInterval

    public init(
        debts: [Debt],
        cashFlow: CashFlow,
        payments: [Payment],
        selectedStrategy: RepaymentStrategy,
        reviewDate: Date = Date(),
        calendar: Calendar = .current
    ) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.selectedStrategy = selectedStrategy
        self.period = MonthlyReviewService.reviewPeriod(containing: reviewDate, calendar: calendar)
        self.paymentChoices = MonthlyReviewService.defaultPaymentChoices(
            debts: debts,
            payments: payments,
            period: period
        )
        self.balanceUpdates = [:]
    }

    public var activeDebts: [Debt] {
        debts.filter { $0.isActive }
    }

    public var canStartReview: Bool {
        !activeDebts.isEmpty
    }

    public func updateCashFlow(
        monthlyIncome: Double,
        fixedExpenses: Double,
        variableExpenses: Double,
        emergencyReserveContribution: Double
    ) {
        cashFlow = CashFlow(
            id: cashFlow.id,
            monthlyIncome: monthlyIncome,
            fixedExpenses: fixedExpenses,
            variableExpenses: variableExpenses,
            emergencyReserveContribution: emergencyReserveContribution,
            updatedAt: Date()
        )
    }

    public func setPaymentChoice(_ choice: MonthlyReviewPaymentChoice, for debtID: UUID) {
        paymentChoices[debtID] = choice
    }

    public func setBalance(_ balance: Double, for debtID: UUID) {
        balanceUpdates[debtID] = balance
    }

    public func complete(reviewDate: Date = Date(), calendar: Calendar = .current) throws -> MonthlyReviewCompletionResult {
        try MonthlyReviewService.completeReview(
            debts: debts,
            cashFlow: cashFlow,
            payments: payments,
            selectedStrategy: selectedStrategy,
            paymentChoices: paymentChoices,
            balanceUpdates: balanceUpdates,
            reviewDate: reviewDate,
            calendar: calendar
        )
    }
}
