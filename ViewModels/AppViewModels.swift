import Foundation

@MainActor
public final class DashboardViewModel {
    public private(set) var debts: [Debt]
    public private(set) var cashFlow: CashFlow
    public private(set) var payments: [Payment]
    public private(set) var selectedStrategy: RepaymentStrategy
    public private(set) var plan: RepaymentPlan

    public var totalDebt: Double {
        activeDebts.reduce(0) { $0 + $1.balance }
    }

    public var originalDebt: Double {
        activeDebts.reduce(0) { $0 + $1.originalBalance }
    }

    public var paidOffPercentage: Double {
        plan.progressPercentage
    }

    public var activeDebts: [Debt] {
        debts.filter { $0.isActive }
    }

    public init(
        debts: [Debt] = SampleData.debts,
        cashFlow: CashFlow = SampleData.cashFlow,
        payments: [Payment] = [],
        selectedStrategy: RepaymentStrategy = .avalanche
    ) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.selectedStrategy = selectedStrategy
        self.plan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: selectedStrategy)
    }

    public func refresh(debts: [Debt], cashFlow: CashFlow, payments: [Payment], selectedStrategy: RepaymentStrategy) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.selectedStrategy = selectedStrategy
        self.plan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: selectedStrategy)
    }
}

@MainActor
public final class PlanViewModel {
    public private(set) var debts: [Debt]
    public private(set) var cashFlow: CashFlow
    public private(set) var selectedStrategy: RepaymentStrategy
    public private(set) var plan: RepaymentPlan

    public init(
        debts: [Debt] = SampleData.debts,
        cashFlow: CashFlow = SampleData.cashFlow,
        selectedStrategy: RepaymentStrategy = .avalanche
    ) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.selectedStrategy = selectedStrategy
        self.plan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: selectedStrategy)
    }

    public func updateStrategy(_ strategy: RepaymentStrategy) {
        selectedStrategy = strategy
        recalculate()
    }

    public func updateCashFlow(_ cashFlow: CashFlow) {
        self.cashFlow = cashFlow
        recalculate()
    }

    public func updateDebts(_ debts: [Debt]) {
        self.debts = debts
        recalculate()
    }

    public func simulatedPlan(extraMonthlyPaymentAdjustment: Double) -> RepaymentPlan {
        RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: cashFlow,
            strategy: selectedStrategy,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment
        )
    }

    private func recalculate() {
        plan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: selectedStrategy)
    }
}

@MainActor
public final class AccountsViewModel {
    public private(set) var debts: [Debt]
    private let store: DebtStoring?

    public init(debts: [Debt] = SampleData.debts, store: DebtStoring? = nil) {
        self.debts = debts
        self.store = store
    }

    public func load() throws {
        guard let store else { return }
        let storedDebts = try store.loadDebts()
        debts = storedDebts.isEmpty ? SampleData.debts : storedDebts
    }

    public func addDebt(_ debt: Debt) throws {
        debts.append(debt)
        try persist()
    }

    public func updateDebt(_ debt: Debt) throws {
        guard let index = debts.firstIndex(where: { $0.id == debt.id }) else { return }
        debts[index] = debt
        try persist()
    }

    public func archiveDebt(id: UUID) throws {
        guard let index = debts.firstIndex(where: { $0.id == id }) else { return }
        debts[index].isActive = false
        debts[index].updatedAt = Date()
        try persist()
    }

    public func markPaidOff(id: UUID) throws {
        guard let index = debts.firstIndex(where: { $0.id == id }) else { return }
        debts[index].balance = 0
        debts[index].isActive = false
        debts[index].updatedAt = Date()
        try persist()
    }

    private func persist() throws {
        try store?.saveDebts(debts)
    }
}

@MainActor
public final class CashFlowViewModel {
    public private(set) var cashFlow: CashFlow
    private let store: CashFlowStoring?

    public var availableForDebtPayment: Double {
        cashFlow.availableForDebtPayment
    }

    public init(cashFlow: CashFlow = SampleData.cashFlow, store: CashFlowStoring? = nil) {
        self.cashFlow = cashFlow
        self.store = store
    }

    public func load() throws {
        guard let store else { return }
        cashFlow = try store.loadCashFlow() ?? SampleData.cashFlow
    }

    public func update(
        monthlyIncome: Double,
        fixedExpenses: Double,
        variableExpenses: Double,
        emergencyReserveContribution: Double
    ) throws {
        cashFlow = CashFlow(
            id: cashFlow.id,
            monthlyIncome: monthlyIncome,
            fixedExpenses: fixedExpenses,
            variableExpenses: variableExpenses,
            emergencyReserveContribution: emergencyReserveContribution,
            updatedAt: Date()
        )
        try store?.saveCashFlow(cashFlow)
    }
}

@MainActor
public final class MilestonesViewModel {
    public private(set) var milestones: [Milestone]

    public init(milestones: [Milestone] = SampleData.milestones) {
        self.milestones = milestones
    }

    public var completedCount: Int {
        milestones.filter { $0.status == .completed }.count
    }

    public var currentMilestone: Milestone? {
        milestones.first { $0.status == .current }
    }
}

@MainActor
public final class SettingsViewModel {
    public private(set) var preferences: UserPreferences
    private let store: UserPreferencesStoring?

    public init(preferences: UserPreferences = .defaultDebtFlowPreferences, store: UserPreferencesStoring? = nil) {
        self.preferences = preferences
        self.store = store
    }

    public func load() throws {
        guard let store else { return }
        preferences = try store.loadUserPreferences() ?? .defaultDebtFlowPreferences
    }

    public func updateStrategy(_ strategy: RepaymentStrategy) throws {
        preferences.selectedStrategy = strategy
        try persist()
    }

    public func updateCurrencyCode(_ currencyCode: String) throws {
        preferences.currencyCode = currencyCode
        try persist()
    }

    public func setNotificationsEnabled(_ enabled: Bool) throws {
        preferences.notificationsEnabled = enabled
        try persist()
    }

    private func persist() throws {
        try store?.saveUserPreferences(preferences)
    }
}

@MainActor
public final class OnboardingViewModel {
    public private(set) var currentStep: Int
    public private(set) var isComplete: Bool
    public let totalSteps: Int

    public init(currentStep: Int = 0, totalSteps: Int = 3, isComplete: Bool = false) {
        self.currentStep = currentStep
        self.totalSteps = max(1, totalSteps)
        self.isComplete = isComplete
    }

    public func advance() {
        if currentStep + 1 >= totalSteps {
            currentStep = totalSteps - 1
            isComplete = true
        } else {
            currentStep += 1
        }
    }

    public func goBack() {
        currentStep = max(0, currentStep - 1)
        isComplete = false
    }
}

@MainActor
public final class SimulationViewModel {
    public private(set) var basePlan: RepaymentPlan
    public private(set) var simulatedPlan: RepaymentPlan
    public private(set) var extraMonthlyPaymentAdjustment: Double
    private var debts: [Debt]
    private var cashFlow: CashFlow
    private var strategy: RepaymentStrategy

    public init(
        debts: [Debt] = SampleData.debts,
        cashFlow: CashFlow = SampleData.cashFlow,
        strategy: RepaymentStrategy = .avalanche,
        extraMonthlyPaymentAdjustment: Double = 0
    ) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.strategy = strategy
        self.extraMonthlyPaymentAdjustment = extraMonthlyPaymentAdjustment
        self.basePlan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: strategy)
        self.simulatedPlan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: cashFlow,
            strategy: strategy,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment
        )
    }

    public func update(extraMonthlyPaymentAdjustment: Double) {
        self.extraMonthlyPaymentAdjustment = extraMonthlyPaymentAdjustment
        simulatedPlan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: cashFlow,
            strategy: strategy,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment
        )
    }
}

@MainActor
public final class PaymentHistoryViewModel {
    public private(set) var payments: [Payment]
    private let store: PaymentStoring?

    public init(payments: [Payment] = [], store: PaymentStoring? = nil) {
        self.payments = payments.sorted { $0.date > $1.date }
        self.store = store
    }

    public func load() throws {
        guard let store else { return }
        payments = try store.loadPayments().sorted { $0.date > $1.date }
    }

    public func addPayment(_ payment: Payment) throws {
        payments.append(payment)
        payments.sort { $0.date > $1.date }
        try store?.savePayments(payments)
    }

    public func payments(for debtID: UUID) -> [Payment] {
        payments.filter { $0.debtId == debtID }
    }
}

public extension UserPreferences {
    static let defaultDebtFlowPreferences = UserPreferences(
        currencyCode: "USD",
        selectedStrategy: .avalanche,
        notificationsEnabled: false,
        dueDateReminderEnabled: false,
        monthlyReviewReminderEnabled: false,
        paymentReminderEnabled: false
    )
}
