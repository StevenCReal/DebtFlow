import Foundation

public struct RepaymentPlan: Equatable, Sendable {
    public var availableToPay: Double
    public var minimumDue: Double
    public var extraToPay: Double
    public var underfunded: Bool
    public var recommendations: [PaymentRecommendation]
    public var projectedPayoffMonths: Int
    public var projectedPayoffDate: Date?
    public var progressPercentage: Double
    public var estimatedInterest: Double
    public var estimatedInterestDifference: Double
    public var paidOffWithinLimit: Bool
}

public enum RepaymentPlanner {
    public static let maxSimulationMonths = 600

    public static func createPlan(
        debts: [Debt],
        cashFlow: CashFlow,
        strategy: RepaymentStrategy,
        extraMonthlyPaymentAdjustment: Double = 0,
        startDate: Date = Date(),
        calendar: Calendar = .current
    ) -> RepaymentPlan {
        let activeDebts = debts.filter { $0.isActive && $0.balance > 0 }
        let availableToPay = max(0, cashFlow.availableForDebtPayment + extraMonthlyPaymentAdjustment)
        let minimumDue = totalMinimumDue(for: activeDebts)
        let extraToPay = max(0, availableToPay - minimumDue)
        let underfunded = availableToPay < minimumDue
        let recommendations = recommendations(
            for: activeDebts,
            availableToPay: availableToPay,
            minimumDue: minimumDue,
            strategy: strategy
        )
        let simulation = simulate(
            debts: activeDebts,
            monthlyPayment: availableToPay,
            strategy: strategy
        )
        let baseline = simulate(
            debts: activeDebts,
            monthlyPayment: max(0, cashFlow.availableForDebtPayment),
            strategy: strategy
        )

        return RepaymentPlan(
            availableToPay: availableToPay,
            minimumDue: minimumDue,
            extraToPay: extraToPay,
            underfunded: underfunded,
            recommendations: recommendations,
            projectedPayoffMonths: simulation.months,
            projectedPayoffDate: projectedPayoffDate(months: simulation.months, from: startDate, calendar: calendar),
            progressPercentage: progressPercentage(for: activeDebts),
            estimatedInterest: simulation.interest,
            estimatedInterestDifference: baseline.interest - simulation.interest,
            paidOffWithinLimit: simulation.paidOff
        )
    }

    public static func totalMinimumDue(for debts: [Debt]) -> Double {
        debts
            .filter { $0.isActive && $0.balance > 0 }
            .reduce(0) { $0 + max(0, $1.minimumPayment) }
    }

    private static func recommendations(
        for debts: [Debt],
        availableToPay: Double,
        minimumDue: Double,
        strategy: RepaymentStrategy
    ) -> [PaymentRecommendation] {
        guard !debts.isEmpty else { return [] }

        var payments = Dictionary(uniqueKeysWithValues: debts.map { ($0.id, 0.0) })

        if availableToPay >= minimumDue {
            for debt in debts {
                payments[debt.id] = max(0, debt.minimumPayment)
            }

            var extra = availableToPay - minimumDue
            for debt in sortedDebts(debts, strategy: strategy) where extra > 0 {
                let extraForDebt = min(extra, max(0, debt.balance - (payments[debt.id] ?? 0)))
                payments[debt.id, default: 0] += extraForDebt
                extra -= extraForDebt
            }
        } else {
            var remaining = availableToPay
            for debt in sortedDebts(debts, strategy: strategy) where remaining > 0 {
                let payment = min(max(0, debt.minimumPayment), remaining)
                payments[debt.id] = payment
                remaining -= payment
            }
        }

        return debts.map { debt in
            let payment = payments[debt.id] ?? 0
            let minimumPayment = availableToPay >= minimumDue ? max(0, debt.minimumPayment) : min(max(0, debt.minimumPayment), payment)
            let extraPayment = max(0, payment - minimumPayment)
            return PaymentRecommendation(
                debtId: debt.id,
                debtName: debt.name,
                recommendedPayment: payment,
                minimumPayment: minimumPayment,
                extraPayment: extraPayment,
                reason: reason(for: debt, strategy: strategy, extraPayment: extraPayment)
            )
        }
    }

    private static func simulate(
        debts: [Debt],
        monthlyPayment: Double,
        strategy: RepaymentStrategy
    ) -> (months: Int, interest: Double, paidOff: Bool) {
        guard !debts.isEmpty else { return (0, 0, true) }
        guard monthlyPayment > 0 else { return (maxSimulationMonths, 0, false) }

        var states = debts.map {
            DebtState(id: $0.id, balance: max(0, $0.balance), apr: max(0, $0.apr), minimumPayment: max(0, $0.minimumPayment), sortDebt: $0)
        }
        var totalInterest = 0.0
        var months = 0

        while months < maxSimulationMonths && states.contains(where: { $0.balance > 0.005 }) {
            months += 1

            for index in states.indices where states[index].balance > 0 {
                let interest = states[index].balance * states[index].apr / 12 / 100
                states[index].balance += interest
                totalInterest += interest
            }

            var remainingPayment = monthlyPayment

            for index in states.indices where remainingPayment > 0 && states[index].balance > 0 {
                let payment = min(states[index].minimumPayment, states[index].balance, remainingPayment)
                states[index].balance -= payment
                remainingPayment -= payment
            }

            let orderedIDs = sortedDebts(states.map(\.sortDebt), strategy: strategy).map(\.id)
            for id in orderedIDs where remainingPayment > 0 {
                guard let index = states.firstIndex(where: { $0.id == id && $0.balance > 0 }) else { continue }
                let payment = min(states[index].balance, remainingPayment)
                states[index].balance -= payment
                remainingPayment -= payment
            }
        }

        let paidOff = !states.contains(where: { $0.balance > 0.005 })
        return (months, totalInterest, paidOff)
    }

    private static func sortedDebts(_ debts: [Debt], strategy: RepaymentStrategy) -> [Debt] {
        switch strategy {
        case .avalanche:
            debts.sorted {
                if $0.apr == $1.apr { return $0.balance < $1.balance }
                return $0.apr > $1.apr
            }
        case .snowball:
            debts.sorted {
                if $0.balance == $1.balance { return $0.apr > $1.apr }
                return $0.balance < $1.balance
            }
        case .customPriority:
            debts.sorted {
                let left = $0.priority ?? Int.max
                let right = $1.priority ?? Int.max
                if left == right { return $0.apr > $1.apr }
                return left < right
            }
        }
    }

    private static func progressPercentage(for debts: [Debt]) -> Double {
        let original = debts.reduce(0) { $0 + max(0, $1.originalBalance) }
        guard original > 0 else { return 0 }
        let remaining = debts.reduce(0) { $0 + max(0, $1.balance) }
        return min(1, max(0, (original - remaining) / original))
    }

    private static func projectedPayoffDate(months: Int, from date: Date, calendar: Calendar) -> Date? {
        guard months > 0 && months <= maxSimulationMonths else { return nil }
        return calendar.date(byAdding: .month, value: months, to: date)
    }

    private static func reason(for debt: Debt, strategy: RepaymentStrategy, extraPayment: Double) -> String {
        guard extraPayment > 0 else { return "Minimum payment" }
        switch strategy {
        case .avalanche:
            return "High interest"
        case .snowball:
            return "Smallest balance"
        case .customPriority:
            return debt.priority == nil ? "Priority fallback" : "Custom priority"
        }
    }
}

private struct DebtState {
    var id: UUID
    var balance: Double
    var apr: Double
    var minimumPayment: Double
    var sortDebt: Debt
}
