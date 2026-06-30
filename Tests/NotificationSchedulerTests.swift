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

    @Test
    func deliverySchedulerCleansDebtFlowRequestsWithoutAuthorizationWhenDisabled() async throws {
        let center = FakeNotificationDeliveryCenter(
            pendingIdentifiers: ["due-date-1", "monthly-review", "other-app-reminder"],
            authorizationGranted: true
        )
        let scheduler = LocalNotificationDeliveryScheduler(center: center)

        try await scheduler.replaceScheduledNotifications(with: [])

        #expect(center.removedIdentifiers == ["due-date-1", "monthly-review"])
        #expect(center.authorizationRequestCount == 0)
        #expect(center.addedNotifications.isEmpty)
    }

    @Test
    func deliverySchedulerDoesNotAddRequestsWhenAuthorizationDenied() async throws {
        let center = FakeNotificationDeliveryCenter(
            pendingIdentifiers: ["payment-monthly"],
            authorizationGranted: false
        )
        let scheduler = LocalNotificationDeliveryScheduler(center: center)

        try await scheduler.replaceScheduledNotifications(with: [
            LocalNotificationRequest(
                id: "monthly-review",
                kind: .monthlyReview,
                titleKey: "notification.review.title",
                bodyKey: "notification.review.body",
                day: 28,
                hour: 18,
                minute: 0
            )
        ])

        #expect(center.removedIdentifiers == ["payment-monthly"])
        #expect(center.authorizationRequestCount == 1)
        #expect(center.addedNotifications.isEmpty)
    }

    @Test
    func deliverySchedulerAddsLocalizedRequestsWhenAuthorizationGranted() async throws {
        let center = FakeNotificationDeliveryCenter(
            pendingIdentifiers: ["other-app-reminder"],
            authorizationGranted: true
        )
        let scheduler = LocalNotificationDeliveryScheduler(center: center)

        try await scheduler.replaceScheduledNotifications(with: [
            LocalNotificationRequest(
                id: "payment-monthly",
                kind: .paymentReminder,
                titleKey: "notification.payment.title",
                bodyKey: "notification.payment.body",
                day: 1,
                hour: 10,
                minute: 0
            )
        ])

        #expect(center.removedIdentifiers.isEmpty)
        #expect(center.authorizationRequestCount == 1)
        #expect(center.addedNotifications.count == 1)
        #expect(center.addedNotifications[0].id == "payment-monthly")
        #expect(center.addedNotifications[0].day == 1)
        #expect(center.addedNotifications[0].hour == 10)
        #expect(!center.addedNotifications[0].title.isEmpty)
        #expect(!center.addedNotifications[0].body.isEmpty)
    }
}

private final class FakeNotificationDeliveryCenter: LocalNotificationDeliveryCenter, @unchecked Sendable {
    private let pendingIdentifiers: [String]
    private let authorizationGranted: Bool
    private(set) var removedIdentifiers: [String] = []
    private(set) var authorizationRequestCount = 0
    private(set) var addedNotifications: [ScheduledLocalNotification] = []

    init(pendingIdentifiers: [String], authorizationGranted: Bool) {
        self.pendingIdentifiers = pendingIdentifiers
        self.authorizationGranted = authorizationGranted
    }

    func pendingNotificationIdentifiers() async -> [String] {
        pendingIdentifiers
    }

    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        removedIdentifiers = identifiers
    }

    func requestAuthorization() async throws -> Bool {
        authorizationRequestCount += 1
        return authorizationGranted
    }

    func add(_ notification: ScheduledLocalNotification) async throws {
        addedNotifications.append(notification)
    }
}
