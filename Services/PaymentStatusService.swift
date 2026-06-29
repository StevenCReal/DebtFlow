import Foundation

public enum PaymentStatusService {
    public static func monthlyPeriod(containing date: Date = Date(), calendar: Calendar = .current) -> DateInterval {
        calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, duration: 0)
    }

    public static func summary(
        for debt: Debt,
        payments: [Payment],
        date: Date = Date(),
        calendar: Calendar = .current,
        dueSoonWindowDays: Int = 5
    ) -> DebtPaymentStatusSummary {
        let period = monthlyPeriod(containing: date, calendar: calendar)
        let amountPaid = payments
            .filter { $0.debtId == debt.id && period.contains($0.date) }
            .reduce(0) { $0 + $1.amount }
        let minimumPayment = max(0, debt.minimumPayment)
        let status: DebtPaymentStatus

        if amountPaid >= minimumPayment && amountPaid > minimumPayment + 0.005 {
            status = .extraPaid
        } else if amountPaid >= minimumPayment {
            status = .minimumPaid
        } else if amountPaid > 0 {
            status = .partiallyRecorded
        } else if isDueSoon(debt: debt, date: date, calendar: calendar, windowDays: dueSoonWindowDays) {
            status = .dueSoon
        } else if isPastDueDay(debt: debt, date: date, calendar: calendar) {
            status = .notRecorded
        } else {
            status = .notDueYet
        }

        return DebtPaymentStatusSummary(
            debtID: debt.id,
            status: status,
            amountPaid: amountPaid,
            minimumPayment: minimumPayment,
            dueDay: debt.dueDay
        )
    }

    public static func summaries(
        debts: [Debt],
        payments: [Payment],
        date: Date = Date(),
        calendar: Calendar = .current
    ) -> [DebtPaymentStatusSummary] {
        debts.filter(\.isActive).map {
            summary(for: $0, payments: payments, date: date, calendar: calendar)
        }
    }

    private static func isDueSoon(debt: Debt, date: Date, calendar: Calendar, windowDays: Int) -> Bool {
        let day = calendar.component(.day, from: date)
        return debt.dueDay >= day && debt.dueDay - day <= windowDays
    }

    private static func isPastDueDay(debt: Debt, date: Date, calendar: Calendar) -> Bool {
        calendar.component(.day, from: date) > debt.dueDay
    }
}
