import Foundation
import Testing
@testable import DebtFlow

@Suite("Payment status")
struct PaymentStatusTests {
    private let date = Date(timeIntervalSince1970: 1_704_931_200) // 2024-01-11

    @Test
    func statusDetectsDueSoonWithoutPayment() {
        let debt = makeDebt(dueDay: 15, minimumPayment: 100)
        let summary = PaymentStatusService.summary(for: debt, payments: [], date: date, calendar: SampleData.calendar)

        #expect(summary.status == .dueSoon)
        #expect(summary.amountPaid == 0)
    }

    @Test
    func statusDetectsPartialMinimumAndExtraPaid() {
        let debt = makeDebt(minimumPayment: 100)
        let partial = Payment(debtId: debt.id, amount: 40, date: date, paymentType: .custom)
        let minimum = Payment(debtId: debt.id, amount: 100, date: date, paymentType: .minimum)
        let extra = Payment(debtId: debt.id, amount: 150, date: date, paymentType: .extra)

        #expect(PaymentStatusService.summary(for: debt, payments: [partial], date: date, calendar: SampleData.calendar).status == .partiallyRecorded)
        #expect(PaymentStatusService.summary(for: debt, payments: [minimum], date: date, calendar: SampleData.calendar).status == .minimumPaid)
        #expect(PaymentStatusService.summary(for: debt, payments: [extra], date: date, calendar: SampleData.calendar).status == .extraPaid)
    }

    @Test
    func statusIgnoresPaymentsOutsideCurrentMonth() {
        let debt = makeDebt(dueDay: 2, minimumPayment: 100)
        let oldPayment = Payment(debtId: debt.id, amount: 100, date: Date(timeIntervalSince1970: 1_701_648_000), paymentType: .minimum)

        let summary = PaymentStatusService.summary(for: debt, payments: [oldPayment], date: date, calendar: SampleData.calendar)

        #expect(summary.status == .notRecorded)
        #expect(summary.amountPaid == 0)
    }

    private func makeDebt(dueDay: Int = 20, minimumPayment: Double = 100) -> Debt {
        Debt(
            name: "Card",
            type: .creditCard,
            balance: 1_000,
            originalBalance: 1_000,
            apr: 20,
            minimumPayment: minimumPayment,
            dueDay: dueDay
        )
    }
}
