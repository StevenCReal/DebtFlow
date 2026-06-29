import Foundation

public enum MonthlyReviewService {
    public static func reviewPeriod(containing date: Date = Date(), calendar: Calendar = .current) -> DateInterval {
        calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, duration: 0)
    }

    public static func defaultPaymentChoices(
        debts: [Debt],
        payments: [Payment],
        period: DateInterval
    ) -> [UUID: MonthlyReviewPaymentChoice] {
        Dictionary(uniqueKeysWithValues: debts.filter(\.isActive).map { debt in
            let hasPayment = payments.contains { $0.debtId == debt.id && period.contains($0.date) }
            return (debt.id, hasPayment ? .alreadyRecorded : .notPaidYet)
        })
    }

    public static func validateCashFlow(_ cashFlow: CashFlow) throws {
        let values = [
            cashFlow.monthlyIncome,
            cashFlow.fixedExpenses,
            cashFlow.variableExpenses,
            cashFlow.emergencyReserveContribution
        ]

        if values.contains(where: { $0 < 0 }) {
            throw MonthlyReviewValidationError.negativeCashFlowField
        }
    }

    public static func completeReview(
        debts: [Debt],
        cashFlow: CashFlow,
        payments: [Payment],
        selectedStrategy: RepaymentStrategy,
        paymentChoices: [UUID: MonthlyReviewPaymentChoice],
        balanceUpdates: [UUID: Double],
        reviewDate: Date = Date(),
        calendar: Calendar = .current
    ) throws -> MonthlyReviewCompletionResult {
        try validateCashFlow(cashFlow)
        for (debtID, balance) in balanceUpdates where balance < 0 {
            throw MonthlyReviewValidationError.negativeBalance(debtID: debtID)
        }

        let period = reviewPeriod(containing: reviewDate, calendar: calendar)
        let plan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: cashFlow,
            strategy: selectedStrategy,
            startDate: reviewDate,
            calendar: calendar
        )
        let newPayments = buildPayments(
            debts: debts,
            recommendations: plan.recommendations,
            choices: paymentChoices,
            existingPayments: payments,
            date: reviewDate,
            period: period
        )
        let updatedDebts = apply(newPayments: newPayments, balanceUpdates: balanceUpdates, to: debts)
        let updatedPlan = RepaymentPlanner.createPlan(
            debts: updatedDebts,
            cashFlow: cashFlow,
            strategy: selectedStrategy,
            startDate: reviewDate,
            calendar: calendar
        )
        let summary = MonthlyReviewSummary(
            paymentsRecordedCount: newPayments.count,
            paymentsRecordedTotal: newPayments.reduce(0) { $0 + $1.amount },
            debtsUpdatedCount: balanceUpdates.count,
            availableToPay: updatedPlan.availableToPay,
            minimumDue: updatedPlan.minimumDue,
            extraToPay: updatedPlan.extraToPay,
            projectedPayoffMonths: updatedPlan.projectedPayoffMonths,
            focusDebtName: updatedPlan.recommendations.max { $0.extraPayment < $1.extraPayment }?.debtName
        )
        let review = MonthlyReview(
            periodStart: period.start,
            periodEnd: period.end,
            completedAt: reviewDate,
            cashFlowSnapshot: cashFlow,
            recordedPaymentIDs: newPayments.map(\.id),
            updatedDebtIDs: Array(balanceUpdates.keys),
            selectedStrategy: selectedStrategy,
            summary: summary
        )

        return MonthlyReviewCompletionResult(
            cashFlow: cashFlow,
            debts: updatedDebts,
            payments: (payments + newPayments).sorted { $0.date > $1.date },
            review: review
        )
    }

    private static func buildPayments(
        debts: [Debt],
        recommendations: [PaymentRecommendation],
        choices: [UUID: MonthlyReviewPaymentChoice],
        existingPayments: [Payment],
        date: Date,
        period: DateInterval
    ) -> [Payment] {
        debts.compactMap { debt in
            guard debt.isActive, let choice = choices[debt.id] else { return nil }
            let paymentInput = paymentInput(for: debt, recommendations: recommendations, choice: choice)
            guard let paymentInput, paymentInput.amount > 0 else { return nil }

            let isDuplicate = existingPayments.contains {
                $0.debtId == debt.id
                    && period.contains($0.date)
                    && abs($0.amount - paymentInput.amount) < 0.01
                    && $0.paymentType == paymentInput.type
            }
            guard !isDuplicate else { return nil }

            return Payment(
                debtId: debt.id,
                amount: paymentInput.amount,
                date: date,
                paymentType: paymentInput.type
            )
        }
    }

    private static func paymentInput(
        for debt: Debt,
        recommendations: [PaymentRecommendation],
        choice: MonthlyReviewPaymentChoice
    ) -> (amount: Double, type: PaymentType)? {
        switch choice {
        case .recommended:
            let amount = recommendations.first { $0.debtId == debt.id }?.recommendedPayment ?? debt.minimumPayment
            return (max(0, amount), amount > debt.minimumPayment ? .extra : .minimum)
        case .minimum:
            return (max(0, debt.minimumPayment), .minimum)
        case .custom(let amount):
            return (max(0, amount), .custom)
        case .notPaidYet, .alreadyRecorded:
            return nil
        }
    }

    private static func apply(
        newPayments: [Payment],
        balanceUpdates: [UUID: Double],
        to debts: [Debt]
    ) -> [Debt] {
        debts.map { debt in
            var updated = debt
            if let balance = balanceUpdates[debt.id] {
                updated.balance = max(0, balance)
            } else {
                let paid = newPayments.filter { $0.debtId == debt.id }.reduce(0) { $0 + $1.amount }
                updated.balance = max(0, debt.balance - paid)
            }

            if updated.balance == 0 {
                updated.isActive = false
            }
            if updated != debt {
                updated.updatedAt = Date()
            }
            return updated
        }
    }
}
