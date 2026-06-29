import Foundation

public enum DebtPaymentStatus: String, Codable, CaseIterable, Equatable, Sendable {
    case notDueYet
    case dueSoon
    case minimumPaid
    case extraPaid
    case partiallyRecorded
    case notRecorded
}

public struct DebtPaymentStatusSummary: Equatable, Sendable {
    public var debtID: UUID
    public var status: DebtPaymentStatus
    public var amountPaid: Double
    public var minimumPayment: Double
    public var dueDay: Int

    public init(debtID: UUID, status: DebtPaymentStatus, amountPaid: Double, minimumPayment: Double, dueDay: Int) {
        self.debtID = debtID
        self.status = status
        self.amountPaid = amountPaid
        self.minimumPayment = minimumPayment
        self.dueDay = dueDay
    }
}
