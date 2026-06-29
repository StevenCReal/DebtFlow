import Foundation
import Testing
@testable import DebtFlow

@Suite("Local persistence")
struct PersistenceTests {
    @Test
    func debtStoreReturnsEmptyDefaultAndPersistsDebts() throws {
        let directory = temporaryDirectory()
        let store = DebtStore(directoryURL: directory)

        #expect(try store.loadDebts().isEmpty)

        try store.saveDebts(SampleData.debts)
        let loaded = try store.loadDebts()

        #expect(loaded == SampleData.debts)
    }

    @Test
    func cashFlowStoreReturnsNilDefaultAndPersistsCashFlow() throws {
        let directory = temporaryDirectory()
        let store = CashFlowStore(directoryURL: directory)

        #expect(try store.loadCashFlow() == nil)

        try store.saveCashFlow(SampleData.cashFlow)
        let loaded = try store.loadCashFlow()

        #expect(loaded == SampleData.cashFlow)
    }

    @Test
    func paymentStoreReturnsEmptyDefaultAndPersistsPayments() throws {
        let directory = temporaryDirectory()
        let debtID = SampleData.debts[0].id
        let payments = [
            Payment(debtId: debtID, amount: 450, date: fixedDate(), note: "Minimum", paymentType: .minimum),
            Payment(debtId: debtID, amount: 250, date: fixedDate(), note: "Extra", paymentType: .extra)
        ]
        let store = PaymentStore(directoryURL: directory)

        #expect(try store.loadPayments().isEmpty)

        try store.savePayments(payments)
        let loaded = try store.loadPayments()

        #expect(loaded == payments)
    }

    @Test
    func userPreferencesStoreReturnsNilDefaultAndPersistsPreferences() throws {
        let directory = temporaryDirectory()
        let preferences = UserPreferences(
            currencyCode: "USD",
            selectedStrategy: .avalanche,
            notificationsEnabled: true,
            dueDateReminderEnabled: true,
            monthlyReviewReminderEnabled: false,
            paymentReminderEnabled: true,
            languageCode: "en"
        )
        let store = UserPreferencesStore(directoryURL: directory)

        #expect(try store.loadUserPreferences() == nil)

        try store.saveUserPreferences(preferences)
        let loaded = try store.loadUserPreferences()

        #expect(loaded == preferences)
    }

    @Test
    func monthlyReviewStoreReturnsEmptyDefaultAndPersistsReviews() throws {
        let directory = temporaryDirectory()
        let store = MonthlyReviewStore(directoryURL: directory)
        let review = sampleMonthlyReview()

        #expect(try store.loadMonthlyReviews().isEmpty)

        try store.saveMonthlyReviews([review])
        let loaded = try store.loadMonthlyReviews()

        #expect(loaded == [review])
    }

    @Test
    func userPreferencesStoreLoadsLegacyPreferencesWithoutOnboardingFlag() throws {
        let directory = temporaryDirectory()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let legacyJSON = """
        {
          "currencyCode" : "USD",
          "dueDateReminderEnabled" : true,
          "id" : "00000000-0000-0000-0000-000000000001",
          "languageCode" : "en",
          "monthlyReviewReminderEnabled" : false,
          "notificationsEnabled" : true,
          "paymentReminderEnabled" : true,
          "selectedStrategy" : "avalanche"
        }
        """
        try legacyJSON.data(using: .utf8)?.write(to: directory.appendingPathComponent("user-preferences.json"))

        let store = UserPreferencesStore(directoryURL: directory)
        let loaded = try store.loadUserPreferences()

        #expect(loaded?.hasCompletedOnboarding == false)
        #expect(loaded?.selectedStrategy == .avalanche)
    }

    @Test
    func localPersistenceContainerStoresAllEntitiesInSharedDirectory() throws {
        let directory = temporaryDirectory()
        let container = LocalPersistenceContainer(directoryURL: directory)
        let preferences = UserPreferences(
            currencyCode: "USD",
            selectedStrategy: .snowball,
            notificationsEnabled: false,
            dueDateReminderEnabled: false,
            monthlyReviewReminderEnabled: true,
            paymentReminderEnabled: false
        )

        try container.debtStore.saveDebts(SampleData.debts)
        try container.cashFlowStore.saveCashFlow(SampleData.cashFlow)
        try container.paymentStore.savePayments([
            Payment(debtId: SampleData.debts[1].id, amount: 700, date: fixedDate(), paymentType: .minimum)
        ])
        try container.userPreferencesStore.saveUserPreferences(preferences)
        try container.monthlyReviewStore.saveMonthlyReviews([sampleMonthlyReview()])

        #expect(try container.debtStore.loadDebts() == SampleData.debts)
        #expect(try container.cashFlowStore.loadCashFlow() == SampleData.cashFlow)
        #expect(try container.paymentStore.loadPayments().count == 1)
        #expect(try container.userPreferencesStore.loadUserPreferences() == preferences)
        #expect(try container.monthlyReviewStore.loadMonthlyReviews().count == 1)
    }

    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("DebtFlowTests")
            .appendingPathComponent(UUID().uuidString)
    }

    private func fixedDate() -> Date {
        Date(timeIntervalSince1970: 1_704_067_200)
    }

    private func sampleMonthlyReview() -> MonthlyReview {
        MonthlyReview(
            periodStart: fixedDate(),
            periodEnd: Date(timeIntervalSince1970: 1_706_745_600),
            completedAt: fixedDate(),
            cashFlowSnapshot: SampleData.cashFlow,
            recordedPaymentIDs: [],
            updatedDebtIDs: [],
            selectedStrategy: .avalanche,
            summary: MonthlyReviewSummary(
                paymentsRecordedCount: 0,
                paymentsRecordedTotal: 0,
                debtsUpdatedCount: 0,
                availableToPay: 7_700,
                minimumDue: 1_650,
                extraToPay: 6_050,
                projectedPayoffMonths: 12,
                focusDebtName: "Chase Card"
            )
        )
    }
}
