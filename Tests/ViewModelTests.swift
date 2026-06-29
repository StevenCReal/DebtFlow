import Foundation
import Testing
@testable import DebtFlow

@MainActor
@Suite("ViewModels")
struct ViewModelTests {
    @Test
    func dashboardSummarizesActiveDebtAndPlan() {
        let viewModel = DashboardViewModel(debts: SampleData.debts, cashFlow: SampleData.cashFlow)

        #expect(viewModel.totalDebt == 68_450)
        #expect(viewModel.originalDebt == 87_000)
        #expect(viewModel.plan.availableToPay == 7_700)
        #expect(viewModel.paidOffPercentage > 0)
    }

    @Test
    func planViewModelRecalculatesWhenStrategyChanges() {
        let viewModel = PlanViewModel(debts: SampleData.debts, cashFlow: SampleData.cashFlow, selectedStrategy: .avalanche)
        let avalancheFirst = viewModel.plan.recommendations.max { $0.extraPayment < $1.extraPayment }?.debtName

        viewModel.updateStrategy(.snowball)
        let snowballFirst = viewModel.plan.recommendations.max { $0.extraPayment < $1.extraPayment }?.debtName

        #expect(avalancheFirst == "Chase Card")
        #expect(snowballFirst == "Chase Card")
        #expect(viewModel.selectedStrategy == .snowball)
        #expect(viewModel.totalRecommendedPayment == viewModel.plan.recommendations.reduce(0) { $0 + $1.recommendedPayment })
    }

    @Test
    func accountsViewModelArchivesAndPersistsWithoutDeleting() throws {
        let store = InMemoryDebtStore(debts: SampleData.debts)
        let viewModel = AccountsViewModel(store: store)

        try viewModel.load()
        try viewModel.archiveDebt(id: SampleData.debts[0].id)

        #expect(viewModel.debts.count == SampleData.debts.count)
        #expect(viewModel.debts[0].isActive == false)
        #expect(store.savedDebts?.count == SampleData.debts.count)
    }

    @Test
    func accountsViewModelPermanentlyDeletesAndPersists() throws {
        let store = InMemoryDebtStore(debts: SampleData.debts)
        let viewModel = AccountsViewModel(store: store)

        try viewModel.load()
        try viewModel.permanentlyDeleteDebt(id: SampleData.debts[0].id)

        #expect(viewModel.debts.count == SampleData.debts.count - 1)
        #expect(!viewModel.debts.contains { $0.id == SampleData.debts[0].id })
        #expect(store.savedDebts?.count == SampleData.debts.count - 1)
    }

    @Test
    func cashFlowViewModelUpdatesAndPersistsAvailablePayment() throws {
        let store = InMemoryCashFlowStore(cashFlow: SampleData.cashFlow)
        let viewModel = CashFlowViewModel(store: store)

        try viewModel.load()
        try viewModel.update(
            monthlyIncome: 8_000,
            fixedExpenses: 2_000,
            variableExpenses: 500,
            emergencyReserveContribution: 300
        )

        #expect(viewModel.availableForDebtPayment == 5_200)
        #expect(store.savedCashFlow?.availableForDebtPayment == 5_200)
    }

    @Test
    func settingsViewModelLoadsDefaultsAndPersistsChanges() throws {
        let store = InMemoryUserPreferencesStore(preferences: nil)
        let viewModel = SettingsViewModel(store: store)

        try viewModel.load()
        try viewModel.updateStrategy(.snowball)
        try viewModel.updateCurrencyCode("HKD")
        try viewModel.setNotificationsEnabled(true)
        try viewModel.setDueDateReminderEnabled(true)
        try viewModel.setPaymentReminderEnabled(true)
        try viewModel.setMonthlyReviewReminderEnabled(true)

        #expect(viewModel.preferences.selectedStrategy == .snowball)
        #expect(viewModel.preferences.currencyCode == "HKD")
        #expect(viewModel.preferences.notificationsEnabled)
        #expect(viewModel.preferences.dueDateReminderEnabled)
        #expect(viewModel.preferences.paymentReminderEnabled)
        #expect(viewModel.preferences.monthlyReviewReminderEnabled)
        #expect(store.savedPreferences?.monthlyReviewReminderEnabled == true)
    }

    @Test
    func appStateLoadsAndPersistsSharedState() {
        let debtStore = InMemoryDebtStore(debts: [SampleData.debts[0]])
        let cashFlowStore = InMemoryCashFlowStore(cashFlow: SampleData.cashFlow)
        let paymentStore = InMemoryPaymentStore(payments: [])
        let preferencesStore = InMemoryUserPreferencesStore(preferences: .defaultDebtFlowPreferences)
        let monthlyReviewStore = InMemoryMonthlyReviewStore(reviews: [])
        let appState = AppStateViewModel(
            debts: [],
            cashFlow: CashFlow(monthlyIncome: 0, fixedExpenses: 0, variableExpenses: 0, emergencyReserveContribution: 0),
            debtStore: debtStore,
            cashFlowStore: cashFlowStore,
            paymentStore: paymentStore,
            userPreferencesStore: preferencesStore,
            monthlyReviewStore: monthlyReviewStore
        )

        appState.load()
        appState.saveDebts(SampleData.debts)
        appState.saveCashFlow(CashFlow(monthlyIncome: 6_000, fixedExpenses: 2_000, variableExpenses: 500, emergencyReserveContribution: 250))
        appState.savePayments([
            Payment(debtId: SampleData.debts[0].id, amount: 125, date: Date(timeIntervalSince1970: 500), paymentType: .custom)
        ], debts: SampleData.debts)
        appState.updateSelectedStrategy(.snowball)
        appState.updateLastSimulationScenario(
            SimulationScenario(
                strategy: .customPriority,
                extraMonthlyPaymentAdjustment: 250,
                emergencyReserveContribution: 400
            )
        )
        let reviewResult = try? MonthlyReviewService.completeReview(
            debts: appState.debts,
            cashFlow: appState.cashFlow,
            payments: appState.payments,
            selectedStrategy: appState.preferences.selectedStrategy,
            paymentChoices: [:],
            balanceUpdates: [:],
            reviewDate: Date(timeIntervalSince1970: 1_704_153_600),
            calendar: SampleData.calendar
        )
        if let reviewResult {
            appState.completeMonthlyReview(reviewResult)
        }

        #expect(appState.debts.count == SampleData.debts.count)
        #expect(appState.cashFlow.availableForDebtPayment == 3_250)
        #expect(appState.payments.first?.amount == 125)
        #expect(appState.monthlyReviews.count == 1)
        #expect(appState.preferences.selectedStrategy == .snowball)
        #expect(appState.preferences.lastSimulationScenario?.strategy == .customPriority)
        #expect(appState.preferences.lastSimulationScenario?.extraMonthlyPaymentAdjustment == 250)
        #expect(debtStore.savedDebts?.count == SampleData.debts.count)
        #expect(cashFlowStore.savedCashFlow?.availableForDebtPayment == 3_250)
        #expect(paymentStore.savedPayments?.first?.amount == 125)
        #expect(monthlyReviewStore.savedReviews?.count == 1)
        #expect(preferencesStore.savedPreferences?.selectedStrategy == .snowball)
        #expect(preferencesStore.savedPreferences?.lastSimulationScenario?.emergencyReserveContribution == 400)
        #expect(appState.revision >= 7)
    }

    @Test
    func onboardingAdvancesAndCompletes() {
        let viewModel = OnboardingViewModel(steps: [
            OnboardingStep(id: 0, iconName: "1.circle", titleKey: "one", messageKey: "one.message", accent: .purple),
            OnboardingStep(id: 1, iconName: "2.circle", titleKey: "two", messageKey: "two.message", accent: .mint)
        ])

        viewModel.advance()
        #expect(!viewModel.isComplete)

        viewModel.advance()
        #expect(viewModel.isComplete)
        #expect(viewModel.currentStep == 1)
    }

    @Test
    func simulationAdjustmentImprovesPayoffTiming() {
        let viewModel = SimulationViewModel(debts: SampleData.debts, cashFlow: SampleData.cashFlow)
        let baseMonths = viewModel.basePlan.projectedPayoffMonths

        viewModel.update(extraMonthlyPaymentAdjustment: 1_000)

        #expect(viewModel.simulatedPlan.projectedPayoffMonths < baseMonths)
        #expect(viewModel.monthsDifference > 0)
        #expect(viewModel.estimatedInterestDifference >= 0)
    }

    @Test
    func simulationUpdatesStrategyAndReserveContribution() {
        let viewModel = SimulationViewModel(debts: SampleData.debts, cashFlow: SampleData.cashFlow)

        viewModel.update(strategy: .snowball)
        viewModel.update(emergencyReserveContribution: 1_000)

        #expect(viewModel.strategy == .snowball)
        #expect(viewModel.emergencyReserveContribution == 1_000)
        #expect(viewModel.simulatedPlan.availableToPay == SampleData.cashFlow.availableForDebtPayment - 1_000)
    }

    @Test
    func simulationViewModelRestoresSavedScenario() {
        let viewModel = SimulationViewModel(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .snowball,
            extraMonthlyPaymentAdjustment: 300,
            emergencyReserveContribution: 600
        )

        #expect(viewModel.strategy == .snowball)
        #expect(viewModel.extraMonthlyPaymentAdjustment == 300)
        #expect(viewModel.emergencyReserveContribution == 600)
        #expect(viewModel.scenario == SimulationScenario(
            strategy: .snowball,
            extraMonthlyPaymentAdjustment: 300,
            emergencyReserveContribution: 600
        ))
    }

    @Test
    func paymentHistorySortsAndFiltersPayments() throws {
        let debtID = SampleData.debts[0].id
        let otherDebtID = SampleData.debts[1].id
        let store = InMemoryPaymentStore(payments: [])
        let viewModel = PaymentHistoryViewModel(store: store)
        let oldPayment = Payment(debtId: debtID, amount: 100, date: Date(timeIntervalSince1970: 100), paymentType: .minimum)
        let recentPayment = Payment(debtId: debtID, amount: 200, date: Date(timeIntervalSince1970: 200), paymentType: .extra)
        let otherPayment = Payment(debtId: otherDebtID, amount: 300, date: Date(timeIntervalSince1970: 300), paymentType: .custom)

        try viewModel.addPayment(oldPayment)
        try viewModel.addPayment(recentPayment)
        try viewModel.addPayment(otherPayment)

        #expect(viewModel.payments.first?.amount == 300)
        #expect(viewModel.payments(for: debtID).map(\.amount) == [200, 100])
        #expect(store.savedPayments?.count == 3)
    }

    @Test
    func paymentRecordingPersistsPaymentAndUpdatesDebtBalance() throws {
        let debtStore = InMemoryDebtStore(debts: SampleData.debts)
        let paymentStore = InMemoryPaymentStore(payments: [])
        let viewModel = PaymentRecordingViewModel(
            debts: SampleData.debts,
            debtStore: debtStore,
            paymentStore: paymentStore
        )
        let debt = SampleData.debts[0]

        let payment = try viewModel.recordPayment(
            debtID: debt.id,
            amount: 250,
            date: Date(timeIntervalSince1970: 400),
            note: "  posted payment  ",
            paymentType: .extra
        )

        #expect(payment.amount == 250)
        #expect(payment.note == "posted payment")
        #expect(viewModel.payments.first?.id == payment.id)
        #expect(viewModel.debts.first { $0.id == debt.id }?.balance == debt.balance - 250)
        #expect(debtStore.savedDebts?.first { $0.id == debt.id }?.balance == debt.balance - 250)
        #expect(paymentStore.savedPayments?.first?.id == payment.id)
    }

    @Test
    func paymentRecordingMarksDebtInactiveWhenPaidOff() throws {
        let debt = Debt(
            name: "Small balance",
            type: .creditCard,
            balance: 100,
            originalBalance: 500,
            apr: 19,
            minimumPayment: 25,
            dueDay: 7
        )
        let viewModel = PaymentRecordingViewModel(debts: [debt])

        try viewModel.recordPayment(debtID: debt.id, amount: 150, paymentType: .custom)

        #expect(viewModel.debts[0].balance == 0)
        #expect(viewModel.debts[0].isActive == false)
    }

    @Test
    func milestonesExposeCurrentAndCompletedCounts() {
        let viewModel = MilestonesViewModel()

        #expect(viewModel.completedCount == 2)
        #expect(viewModel.totalCount == 5)
        #expect(viewModel.lockedCount == 2)
        #expect(viewModel.completionProgress == 0.4)
        #expect(viewModel.currentMilestone?.title == "milestones.paid50.title")
        #expect(viewModel.nextLockedMilestone?.title == "milestones.paid75.title")
    }

    @Test
    func milestonesDeriveProgressFromDebtsAndPayments() {
        let debt = Debt(
            name: "Card",
            type: .creditCard,
            balance: 400,
            originalBalance: 1_000,
            apr: 18,
            minimumPayment: 50,
            dueDay: 10
        )
        let payment = Payment(debtId: debt.id, amount: 100, date: Date(timeIntervalSince1970: 1_000), paymentType: .extra)

        let viewModel = MilestonesViewModel(debts: [debt], payments: [payment])

        #expect(viewModel.completedCount == 3)
        #expect(viewModel.currentMilestone?.title == "milestones.paid75.title")
        #expect(viewModel.nextLockedMilestone?.title == "milestones.debtFree.title")
        #expect(viewModel.milestones.map(\.title) == [
            "milestones.firstPayment.title",
            "milestones.paid25.title",
            "milestones.paid50.title",
            "milestones.paid75.title",
            "milestones.debtFree.title"
        ])
    }
}

private final class InMemoryDebtStore: DebtStoring {
    var debts: [Debt]
    var savedDebts: [Debt]?

    init(debts: [Debt]) {
        self.debts = debts
    }

    func loadDebts() throws -> [Debt] {
        debts
    }

    func saveDebts(_ debts: [Debt]) throws {
        savedDebts = debts
        self.debts = debts
    }
}

private final class InMemoryCashFlowStore: CashFlowStoring {
    var cashFlow: CashFlow?
    var savedCashFlow: CashFlow?

    init(cashFlow: CashFlow?) {
        self.cashFlow = cashFlow
    }

    func loadCashFlow() throws -> CashFlow? {
        cashFlow
    }

    func saveCashFlow(_ cashFlow: CashFlow) throws {
        savedCashFlow = cashFlow
        self.cashFlow = cashFlow
    }
}

private final class InMemoryPaymentStore: PaymentStoring {
    var payments: [Payment]
    var savedPayments: [Payment]?

    init(payments: [Payment]) {
        self.payments = payments
    }

    func loadPayments() throws -> [Payment] {
        payments
    }

    func savePayments(_ payments: [Payment]) throws {
        savedPayments = payments
        self.payments = payments
    }
}

private final class InMemoryUserPreferencesStore: UserPreferencesStoring {
    var preferences: UserPreferences?
    var savedPreferences: UserPreferences?

    init(preferences: UserPreferences?) {
        self.preferences = preferences
    }

    func loadUserPreferences() throws -> UserPreferences? {
        preferences
    }

    func saveUserPreferences(_ preferences: UserPreferences) throws {
        savedPreferences = preferences
        self.preferences = preferences
    }
}

private final class InMemoryMonthlyReviewStore: MonthlyReviewStoring {
    var reviews: [MonthlyReview]
    var savedReviews: [MonthlyReview]?

    init(reviews: [MonthlyReview]) {
        self.reviews = reviews
    }

    func loadMonthlyReviews() throws -> [MonthlyReview] {
        reviews
    }

    func saveMonthlyReviews(_ reviews: [MonthlyReview]) throws {
        savedReviews = reviews
        self.reviews = reviews
    }
}
