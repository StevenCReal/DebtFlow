import Foundation

public struct MonthlyReview: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var periodStart: Date
    public var periodEnd: Date
    public var completedAt: Date
    public var cashFlowSnapshot: CashFlow
    public var recordedPaymentIDs: [UUID]
    public var updatedDebtIDs: [UUID]
    public var selectedStrategy: RepaymentStrategy
    public var summary: MonthlyReviewSummary

    public init(
        id: UUID = UUID(),
        periodStart: Date,
        periodEnd: Date,
        completedAt: Date = Date(),
        cashFlowSnapshot: CashFlow,
        recordedPaymentIDs: [UUID],
        updatedDebtIDs: [UUID],
        selectedStrategy: RepaymentStrategy,
        summary: MonthlyReviewSummary
    ) {
        self.id = id
        self.periodStart = periodStart
        self.periodEnd = periodEnd
        self.completedAt = completedAt
        self.cashFlowSnapshot = cashFlowSnapshot
        self.recordedPaymentIDs = recordedPaymentIDs
        self.updatedDebtIDs = updatedDebtIDs
        self.selectedStrategy = selectedStrategy
        self.summary = summary
    }
}

public struct MonthlyReviewSummary: Codable, Equatable, Sendable {
    public var paymentsRecordedCount: Int
    public var paymentsRecordedTotal: Double
    public var debtsUpdatedCount: Int
    public var availableToPay: Double
    public var minimumDue: Double
    public var extraToPay: Double
    public var projectedPayoffMonths: Int
    public var focusDebtName: String?

    public init(
        paymentsRecordedCount: Int,
        paymentsRecordedTotal: Double,
        debtsUpdatedCount: Int,
        availableToPay: Double,
        minimumDue: Double,
        extraToPay: Double,
        projectedPayoffMonths: Int,
        focusDebtName: String?
    ) {
        self.paymentsRecordedCount = paymentsRecordedCount
        self.paymentsRecordedTotal = paymentsRecordedTotal
        self.debtsUpdatedCount = debtsUpdatedCount
        self.availableToPay = availableToPay
        self.minimumDue = minimumDue
        self.extraToPay = extraToPay
        self.projectedPayoffMonths = projectedPayoffMonths
        self.focusDebtName = focusDebtName
    }
}

public enum MonthlyReviewPaymentChoice: Equatable, Sendable {
    case recommended
    case minimum
    case custom(Double)
    case notPaidYet
    case alreadyRecorded
}

public struct MonthlyReviewCompletionResult: Equatable, Sendable {
    public var cashFlow: CashFlow
    public var debts: [Debt]
    public var payments: [Payment]
    public var review: MonthlyReview

    public init(cashFlow: CashFlow, debts: [Debt], payments: [Payment], review: MonthlyReview) {
        self.cashFlow = cashFlow
        self.debts = debts
        self.payments = payments
        self.review = review
    }
}

public enum MonthlyReviewValidationError: Error, Equatable, Sendable {
    case negativeCashFlowField
    case negativeBalance(debtID: UUID)
}
