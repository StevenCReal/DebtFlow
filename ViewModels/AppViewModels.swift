import Foundation
import Observation

@Observable
@MainActor
public final class AppStateViewModel {
    public private(set) var debts: [Debt]
    public private(set) var cashFlow: CashFlow
    public private(set) var payments: [Payment]
    public private(set) var preferences: UserPreferences
    public private(set) var monthlyReviews: [MonthlyReview]
    public private(set) var revision: Int
    public private(set) var lastErrorMessage: String?

    private let debtStore: DebtStoring
    private let cashFlowStore: CashFlowStoring
    private let paymentStore: PaymentStoring
    private let userPreferencesStore: UserPreferencesStoring
    private let monthlyReviewStore: MonthlyReviewStoring

    public init(
        debts: [Debt] = SampleData.debts,
        cashFlow: CashFlow = SampleData.cashFlow,
        payments: [Payment] = [],
        preferences: UserPreferences = .defaultDebtFlowPreferences,
        monthlyReviews: [MonthlyReview] = [],
        debtStore: DebtStoring = LocalPersistenceContainer.appContainer().debtStore,
        cashFlowStore: CashFlowStoring = LocalPersistenceContainer.appContainer().cashFlowStore,
        paymentStore: PaymentStoring = LocalPersistenceContainer.appContainer().paymentStore,
        userPreferencesStore: UserPreferencesStoring = LocalPersistenceContainer.appContainer().userPreferencesStore,
        monthlyReviewStore: MonthlyReviewStoring = LocalPersistenceContainer.appContainer().monthlyReviewStore
    ) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments.sorted { $0.date > $1.date }
        self.preferences = preferences
        self.monthlyReviews = monthlyReviews.sorted { $0.completedAt > $1.completedAt }
        self.revision = 0
        self.debtStore = debtStore
        self.cashFlowStore = cashFlowStore
        self.paymentStore = paymentStore
        self.userPreferencesStore = userPreferencesStore
        self.monthlyReviewStore = monthlyReviewStore
    }

    public func load() {
        do {
            let storedDebts = try debtStore.loadDebts()
            debts = storedDebts.isEmpty ? debts : storedDebts
            cashFlow = try cashFlowStore.loadCashFlow() ?? cashFlow
            payments = try paymentStore.loadPayments().sorted { $0.date > $1.date }
            preferences = try userPreferencesStore.loadUserPreferences() ?? preferences
            monthlyReviews = try monthlyReviewStore.loadMonthlyReviews().sorted { $0.completedAt > $1.completedAt }
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func saveDebts(_ debts: [Debt]) {
        do {
            self.debts = debts
            try debtStore.saveDebts(debts)
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func saveCashFlow(_ cashFlow: CashFlow) {
        do {
            self.cashFlow = cashFlow
            try cashFlowStore.saveCashFlow(cashFlow)
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func savePayments(_ payments: [Payment], debts: [Debt]) {
        do {
            self.payments = payments.sorted { $0.date > $1.date }
            self.debts = debts
            try paymentStore.savePayments(self.payments)
            try debtStore.saveDebts(debts)
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func savePreferences(_ preferences: UserPreferences) {
        do {
            self.preferences = preferences
            try userPreferencesStore.saveUserPreferences(preferences)
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func saveMonthlyReviews(_ reviews: [MonthlyReview]) {
        do {
            self.monthlyReviews = reviews.sorted { $0.completedAt > $1.completedAt }
            try monthlyReviewStore.saveMonthlyReviews(self.monthlyReviews)
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func completeMonthlyReview(_ result: MonthlyReviewCompletionResult) {
        do {
            cashFlow = result.cashFlow
            debts = result.debts
            payments = result.payments.sorted { $0.date > $1.date }
            monthlyReviews.insert(result.review, at: 0)
            monthlyReviews.sort { $0.completedAt > $1.completedAt }
            try cashFlowStore.saveCashFlow(cashFlow)
            try debtStore.saveDebts(debts)
            try paymentStore.savePayments(payments)
            try monthlyReviewStore.saveMonthlyReviews(monthlyReviews)
            markChanged()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    public func updateSelectedStrategy(_ strategy: RepaymentStrategy) {
        var updatedPreferences = preferences
        updatedPreferences.selectedStrategy = strategy
        savePreferences(updatedPreferences)
    }

    public func updateLastSimulationScenario(_ scenario: SimulationScenario) {
        var updatedPreferences = preferences
        updatedPreferences.lastSimulationScenario = scenario
        savePreferences(updatedPreferences)
    }

    private func markChanged() {
        revision += 1
        lastErrorMessage = nil
    }
}

@MainActor
public final class DashboardViewModel {
    public private(set) var debts: [Debt]
    public private(set) var cashFlow: CashFlow
    public private(set) var payments: [Payment]
    public private(set) var monthlyReviews: [MonthlyReview]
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
        monthlyReviews: [MonthlyReview] = [],
        selectedStrategy: RepaymentStrategy = .avalanche
    ) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.monthlyReviews = monthlyReviews.sorted { $0.completedAt > $1.completedAt }
        self.selectedStrategy = selectedStrategy
        self.plan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: selectedStrategy)
    }

    public func refresh(debts: [Debt], cashFlow: CashFlow, payments: [Payment], monthlyReviews: [MonthlyReview], selectedStrategy: RepaymentStrategy) {
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.monthlyReviews = monthlyReviews.sorted { $0.completedAt > $1.completedAt }
        self.selectedStrategy = selectedStrategy
        self.plan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: selectedStrategy)
    }
}

@Observable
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

    public var totalRecommendedPayment: Double {
        plan.recommendations.reduce(0) { $0 + $1.recommendedPayment }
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

    public var activeDebts: [Debt] {
        debts.filter { $0.isActive }
    }

    public var archivedDebts: [Debt] {
        debts.filter { !$0.isActive }
    }

    public var totalBalance: Double {
        activeDebts.reduce(0) { $0 + $1.balance }
    }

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

    public func permanentlyDeleteDebt(id: UUID) throws {
        debts.removeAll { $0.id == id }
        try persist()
    }

    public func progress(for debt: Debt) -> Double {
        guard debt.originalBalance > 0 else { return 0 }
        return min(1, max(0, (debt.originalBalance - debt.balance) / debt.originalBalance))
    }

    private func persist() throws {
        try store?.saveDebts(debts)
    }
}

@Observable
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

    public convenience init(debts: [Debt], payments: [Payment]) {
        self.init(milestones: Self.makeMilestones(debts: debts, payments: payments))
    }

    public var completedCount: Int {
        milestones.filter { $0.status == .completed }.count
    }

    public var totalCount: Int {
        milestones.count
    }

    public var lockedCount: Int {
        milestones.filter { $0.status == .locked }.count
    }

    public var completionProgress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    public var currentMilestone: Milestone? {
        milestones.first { $0.status == .current }
    }

    public var nextLockedMilestone: Milestone? {
        milestones.first { $0.status == .locked }
    }

    private static func makeMilestones(debts: [Debt], payments: [Payment]) -> [Milestone] {
        let totalOriginalBalance = debts.reduce(0) { $0 + max($1.originalBalance, $1.balance) }
        let totalRemainingBalance = debts.reduce(0) { $0 + max(0, $1.balance) }
        let paidProgress = totalOriginalBalance > 0
            ? min(1, max(0, (totalOriginalBalance - totalRemainingBalance) / totalOriginalBalance))
            : 0
        let hasPayment = !payments.isEmpty
        let isDebtFree = totalOriginalBalance > 0 && totalRemainingBalance <= 0.005

        let milestoneInputs: [(title: String, subtitle: String, isComplete: Bool)] = [
            ("milestones.firstPayment.title", "milestones.firstPayment.subtitle", hasPayment),
            ("milestones.paid25.title", "milestones.paid25.subtitle", paidProgress >= 0.25),
            ("milestones.paid50.title", "milestones.paid50.subtitle", paidProgress >= 0.50),
            ("milestones.paid75.title", "milestones.paid75.subtitle", paidProgress >= 0.75),
            ("milestones.debtFree.title", "milestones.debtFree.subtitle", isDebtFree)
        ]

        var didAssignCurrent = false
        return milestoneInputs.map { input in
            let status: MilestoneStatus
            if input.isComplete {
                status = .completed
            } else if !didAssignCurrent {
                didAssignCurrent = true
                status = .current
            } else {
                status = .locked
            }

            return Milestone(
                title: input.title,
                subtitle: input.subtitle,
                dateText: dateTextKey(for: status),
                status: status
            )
        }
    }

    private static func dateTextKey(for status: MilestoneStatus) -> String {
        switch status {
        case .completed: "milestones.status.completed"
        case .current: "milestones.status.current"
        case .locked: "milestones.status.locked"
        }
    }
}

@Observable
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

    public func setDueDateReminderEnabled(_ enabled: Bool) throws {
        preferences.dueDateReminderEnabled = enabled
        try persist()
    }

    public func setMonthlyReviewReminderEnabled(_ enabled: Bool) throws {
        preferences.monthlyReviewReminderEnabled = enabled
        try persist()
    }

    public func setPaymentReminderEnabled(_ enabled: Bool) throws {
        preferences.paymentReminderEnabled = enabled
        try persist()
    }

    private func persist() throws {
        try store?.saveUserPreferences(preferences)
    }
}

@Observable
@MainActor
public final class OnboardingViewModel {
    public private(set) var currentStep: Int
    public private(set) var isComplete: Bool
    public let steps: [OnboardingStep]

    public var totalSteps: Int {
        steps.count
    }

    public var currentStepContent: OnboardingStep {
        steps[currentStep]
    }

    public var canGoBack: Bool {
        currentStep > 0
    }

    public var isLastStep: Bool {
        currentStep == totalSteps - 1
    }

    public init(
        currentStep: Int = 0,
        steps: [OnboardingStep] = OnboardingStep.defaultSteps,
        isComplete: Bool = false
    ) {
        let safeSteps = steps.isEmpty ? OnboardingStep.defaultSteps : steps
        self.currentStep = currentStep
        self.steps = safeSteps
        self.isComplete = isComplete
        self.currentStep = min(max(0, currentStep), safeSteps.count - 1)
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

public struct OnboardingStep: Identifiable, Equatable, Sendable {
    public var id: Int
    public var iconName: String
    public var titleKey: String
    public var messageKey: String
    public var accent: OnboardingAccent

    public init(id: Int, iconName: String, titleKey: String, messageKey: String, accent: OnboardingAccent) {
        self.id = id
        self.iconName = iconName
        self.titleKey = titleKey
        self.messageKey = messageKey
        self.accent = accent
    }

    public static let defaultSteps: [OnboardingStep] = [
        OnboardingStep(
            id: 0,
            iconName: "chart.pie.fill",
            titleKey: "onboarding.step1.title",
            messageKey: "onboarding.step1.message",
            accent: .purple
        ),
        OnboardingStep(
            id: 1,
            iconName: "list.bullet.clipboard.fill",
            titleKey: "onboarding.step2.title",
            messageKey: "onboarding.step2.message",
            accent: .coral
        ),
        OnboardingStep(
            id: 2,
            iconName: "sparkles",
            titleKey: "onboarding.step3.title",
            messageKey: "onboarding.step3.message",
            accent: .mint
        )
    ]
}

public enum OnboardingAccent: Sendable {
    case purple
    case coral
    case mint
}

@Observable
@MainActor
public final class SimulationViewModel {
    public private(set) var basePlan: RepaymentPlan
    public private(set) var simulatedPlan: RepaymentPlan
    public private(set) var extraMonthlyPaymentAdjustment: Double
    public private(set) var emergencyReserveContribution: Double
    public private(set) var strategy: RepaymentStrategy
    private var debts: [Debt]
    private var baseCashFlow: CashFlow

    public init(
        debts: [Debt] = SampleData.debts,
        cashFlow: CashFlow = SampleData.cashFlow,
        strategy: RepaymentStrategy = .avalanche,
        extraMonthlyPaymentAdjustment: Double = 0,
        emergencyReserveContribution: Double? = nil
    ) {
        self.debts = debts
        self.baseCashFlow = cashFlow
        self.strategy = strategy
        self.extraMonthlyPaymentAdjustment = extraMonthlyPaymentAdjustment
        self.emergencyReserveContribution = emergencyReserveContribution ?? cashFlow.emergencyReserveContribution
        self.basePlan = RepaymentPlanner.createPlan(debts: debts, cashFlow: cashFlow, strategy: strategy)
        self.simulatedPlan = RepaymentPlanner.createPlan(
            debts: debts,
            cashFlow: CashFlow(
                id: cashFlow.id,
                monthlyIncome: cashFlow.monthlyIncome,
                fixedExpenses: cashFlow.fixedExpenses,
                variableExpenses: cashFlow.variableExpenses,
                emergencyReserveContribution: emergencyReserveContribution ?? cashFlow.emergencyReserveContribution,
                updatedAt: cashFlow.updatedAt
            ),
            strategy: strategy,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment
        )
    }

    public func update(extraMonthlyPaymentAdjustment: Double) {
        self.extraMonthlyPaymentAdjustment = extraMonthlyPaymentAdjustment
        recalculate()
    }

    public func update(strategy: RepaymentStrategy) {
        self.strategy = strategy
        recalculate()
    }

    public func update(emergencyReserveContribution: Double) {
        self.emergencyReserveContribution = max(0, emergencyReserveContribution)
        recalculate()
    }

    public var monthsDifference: Int {
        basePlan.projectedPayoffMonths - simulatedPlan.projectedPayoffMonths
    }

    public var estimatedInterestDifference: Double {
        basePlan.estimatedInterest - simulatedPlan.estimatedInterest
    }

    public var scenario: SimulationScenario {
        SimulationScenario(
            strategy: strategy,
            extraMonthlyPaymentAdjustment: extraMonthlyPaymentAdjustment,
            emergencyReserveContribution: emergencyReserveContribution
        )
    }

    private func recalculate() {
        let cashFlow = CashFlow(
            id: baseCashFlow.id,
            monthlyIncome: baseCashFlow.monthlyIncome,
            fixedExpenses: baseCashFlow.fixedExpenses,
            variableExpenses: baseCashFlow.variableExpenses,
            emergencyReserveContribution: emergencyReserveContribution,
            updatedAt: baseCashFlow.updatedAt
        )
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

@Observable
@MainActor
public final class PaymentRecordingViewModel {
    public private(set) var debts: [Debt]
    public private(set) var payments: [Payment]
    private let debtStore: DebtStoring?
    private let paymentStore: PaymentStoring?

    public var activeDebts: [Debt] {
        debts.filter { $0.isActive }
    }

    public init(
        debts: [Debt] = SampleData.debts,
        payments: [Payment] = [],
        debtStore: DebtStoring? = nil,
        paymentStore: PaymentStoring? = nil
    ) {
        self.debts = debts
        self.payments = payments.sorted { $0.date > $1.date }
        self.debtStore = debtStore
        self.paymentStore = paymentStore
    }

    public func load() throws {
        if let debtStore {
            let loadedDebts = try debtStore.loadDebts()
            debts = loadedDebts.isEmpty ? debts : loadedDebts
        }
        if let paymentStore {
            payments = try paymentStore.loadPayments().sorted { $0.date > $1.date }
        }
    }

    @discardableResult
    public func recordPayment(
        debtID: UUID,
        amount: Double,
        date: Date = Date(),
        note: String = "",
        paymentType: PaymentType = .custom
    ) throws -> Payment {
        let safeAmount = max(0, amount)
        let payment = Payment(
            debtId: debtID,
            amount: safeAmount,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            paymentType: paymentType
        )

        guard let debtIndex = debts.firstIndex(where: { $0.id == debtID }) else {
            return payment
        }

        payments.append(payment)
        payments.sort { $0.date > $1.date }
        debts[debtIndex].balance = max(0, debts[debtIndex].balance - safeAmount)
        debts[debtIndex].updatedAt = Date()
        if debts[debtIndex].balance == 0 {
            debts[debtIndex].isActive = false
        }

        try debtStore?.saveDebts(debts)
        try paymentStore?.savePayments(payments)
        return payment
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
