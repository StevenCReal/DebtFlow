import Foundation

public struct DebtFlowBackup: Codable, Equatable, Sendable {
    public var schemaVersion: Int
    public var exportedAt: Date
    public var debts: [Debt]
    public var cashFlow: CashFlow
    public var payments: [Payment]
    public var preferences: UserPreferences
    public var monthlyReviews: [MonthlyReview]

    public init(
        schemaVersion: Int = 1,
        exportedAt: Date = Date(),
        debts: [Debt],
        cashFlow: CashFlow,
        payments: [Payment],
        preferences: UserPreferences,
        monthlyReviews: [MonthlyReview]
    ) {
        self.schemaVersion = schemaVersion
        self.exportedAt = exportedAt
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.preferences = preferences
        self.monthlyReviews = monthlyReviews
    }
}
