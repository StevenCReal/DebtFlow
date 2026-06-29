import Testing
@testable import DebtFlow

@Suite("Local notifications")
struct NotificationSchedulerTests {
    @Test
    func plannerReturnsNoRequestsWhenNotificationsDisabled() {
        let preferences = UserPreferences.defaultDebtFlowPreferences
        let planner = LocalNotificationPlanner()

        let requests = planner.makeRequests(preferences: preferences, debts: SampleData.debts)

        #expect(requests.isEmpty)
    }

    @Test
    func plannerCreatesRequestsForEnabledReminderTypes() {
        let preferences = UserPreferences(
            currencyCode: "USD",
            selectedStrategy: .avalanche,
            notificationsEnabled: true,
            dueDateReminderEnabled: true,
            monthlyReviewReminderEnabled: true,
            paymentReminderEnabled: true
        )
        let planner = LocalNotificationPlanner()

        let requests = planner.makeRequests(preferences: preferences, debts: SampleData.debts)

        #expect(requests.filter { $0.kind == .dueDateReminder }.count == SampleData.debts.count)
        #expect(requests.contains { $0.kind == .paymentReminder })
        #expect(requests.contains { $0.kind == .monthlyReview })
        #expect(requests.allSatisfy { $0.repeatsMonthly })
    }

    @Test
    func dueDateReminderSkipsInactiveDebtsAndClampsDay() {
        let activeDebt = Debt(
            name: "Early due date",
            type: .creditCard,
            balance: 100,
            originalBalance: 200,
            apr: 12,
            minimumPayment: 20,
            dueDay: 1
        )
        let inactiveDebt = Debt(
            name: "Closed",
            type: .personalLoan,
            balance: 0,
            originalBalance: 200,
            apr: 8,
            minimumPayment: 0,
            dueDay: 30,
            isActive: false
        )
        let preferences = UserPreferences(
            currencyCode: "USD",
            selectedStrategy: .snowball,
            notificationsEnabled: true,
            dueDateReminderEnabled: true,
            monthlyReviewReminderEnabled: false,
            paymentReminderEnabled: false
        )
        let planner = LocalNotificationPlanner()

        let requests = planner.makeRequests(preferences: preferences, debts: [activeDebt, inactiveDebt])

        #expect(requests.count == 1)
        #expect(requests[0].day == 1)
        #expect(requests[0].id == "due-date-\(activeDebt.id.uuidString)")
    }

    @Test
    func debtFlowNotificationIdentifierMatcherIncludesDynamicAndLegacyIDs() {
        #expect(LocalNotificationIdentifier.isDebtFlowIdentifier("due-date-00000000-0000-0000-0000-000000000001"))
        #expect(LocalNotificationIdentifier.isDebtFlowIdentifier("payment-monthly"))
        #expect(LocalNotificationIdentifier.isDebtFlowIdentifier("monthly-review"))
        #expect(LocalNotificationIdentifier.isDebtFlowIdentifier(LocalNotificationKind.paymentReminder.rawValue))
        #expect(!LocalNotificationIdentifier.isDebtFlowIdentifier("other-app-reminder"))
    }
}
