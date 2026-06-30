import Foundation

public enum LocalNotificationKind: String, Codable, CaseIterable, Sendable {
    case dueDateReminder
    case paymentReminder
    case monthlyReview
}

public struct LocalNotificationRequest: Identifiable, Equatable, Sendable {
    public var id: String
    public var kind: LocalNotificationKind
    public var titleKey: String
    public var bodyKey: String
    public var day: Int
    public var hour: Int
    public var minute: Int
    public var repeatsMonthly: Bool

    public init(
        id: String,
        kind: LocalNotificationKind,
        titleKey: String,
        bodyKey: String,
        day: Int,
        hour: Int,
        minute: Int,
        repeatsMonthly: Bool = true
    ) {
        self.id = id
        self.kind = kind
        self.titleKey = titleKey
        self.bodyKey = bodyKey
        self.day = day
        self.hour = hour
        self.minute = minute
        self.repeatsMonthly = repeatsMonthly
    }
}

public enum LocalNotificationIdentifier {
    public static let dueDatePrefix = "due-date-"
    public static let paymentMonthly = "payment-monthly"
    public static let monthlyReview = "monthly-review"

    public static func isDebtFlowIdentifier(_ identifier: String) -> Bool {
        identifier.hasPrefix(dueDatePrefix)
            || identifier == paymentMonthly
            || identifier == monthlyReview
            || LocalNotificationKind.allCases.map(\.rawValue).contains(identifier)
    }
}

public protocol LocalNotificationPlanning {
    func makeRequests(preferences: UserPreferences, debts: [Debt]) -> [LocalNotificationRequest]
}

public struct LocalNotificationPlanner: LocalNotificationPlanning {
    public init() {}

    public func makeRequests(preferences: UserPreferences, debts: [Debt]) -> [LocalNotificationRequest] {
        guard preferences.notificationsEnabled else { return [] }

        var requests: [LocalNotificationRequest] = []
        let activeDebts = debts.filter(\.isActive)

        if preferences.dueDateReminderEnabled {
            requests += activeDebts.map { debt in
                LocalNotificationRequest(
                    id: "due-date-\(debt.id.uuidString)",
                    kind: .dueDateReminder,
                    titleKey: "notification.dueDate.title",
                    bodyKey: "notification.dueDate.body",
                    day: reminderDay(before: debt.dueDay),
                    hour: 9,
                    minute: 0
                )
            }
        }

        if preferences.paymentReminderEnabled && !activeDebts.isEmpty {
            requests.append(
                LocalNotificationRequest(
                    id: "payment-monthly",
                    kind: .paymentReminder,
                    titleKey: "notification.payment.title",
                    bodyKey: "notification.payment.body",
                    day: 1,
                    hour: 10,
                    minute: 0
                )
            )
        }

        if preferences.monthlyReviewReminderEnabled {
            requests.append(
                LocalNotificationRequest(
                    id: "monthly-review",
                    kind: .monthlyReview,
                    titleKey: "notification.review.title",
                    bodyKey: "notification.review.body",
                    day: 28,
                    hour: 18,
                    minute: 0
                )
            )
        }

        return requests
    }

    private func reminderDay(before dueDay: Int) -> Int {
        min(28, max(1, dueDay - 2))
    }
}

public protocol LocalNotificationScheduling: Sendable {
    func replaceScheduledNotifications(with requests: [LocalNotificationRequest]) async throws
}

public struct ScheduledLocalNotification: Equatable, Sendable {
    public var id: String
    public var title: String
    public var body: String
    public var day: Int
    public var hour: Int
    public var minute: Int
    public var repeatsMonthly: Bool

    public init(
        id: String,
        title: String,
        body: String,
        day: Int,
        hour: Int,
        minute: Int,
        repeatsMonthly: Bool
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.day = day
        self.hour = hour
        self.minute = minute
        self.repeatsMonthly = repeatsMonthly
    }
}

public protocol LocalNotificationDeliveryCenter: Sendable {
    func pendingNotificationIdentifiers() async -> [String]
    func removePendingNotificationRequests(withIdentifiers identifiers: [String])
    func requestAuthorization() async throws -> Bool
    func add(_ notification: ScheduledLocalNotification) async throws
}

public struct LocalNotificationDeliveryScheduler<DeliveryCenter: LocalNotificationDeliveryCenter>: LocalNotificationScheduling {
    private let center: DeliveryCenter

    public init(center: DeliveryCenter) {
        self.center = center
    }

    public func replaceScheduledNotifications(with requests: [LocalNotificationRequest]) async throws {
        let existingDebtFlowIdentifiers = await center.pendingNotificationIdentifiers()
            .filter(LocalNotificationIdentifier.isDebtFlowIdentifier)
        center.removePendingNotificationRequests(withIdentifiers: existingDebtFlowIdentifiers)

        guard !requests.isEmpty else { return }

        let granted = try await center.requestAuthorization()
        guard granted else { return }

        for request in requests {
            try await center.add(
                ScheduledLocalNotification(
                    id: request.id,
                    title: String(localized: String.LocalizationValue(request.titleKey)),
                    body: String(localized: String.LocalizationValue(request.bodyKey)),
                    day: request.day,
                    hour: request.hour,
                    minute: request.minute,
                    repeatsMonthly: request.repeatsMonthly
                )
            )
        }
    }
}

#if canImport(UserNotifications)
import UserNotifications

public struct UserNotificationsLocalScheduler: LocalNotificationScheduling, @unchecked Sendable {
    private let scheduler: LocalNotificationDeliveryScheduler<UserNotificationDeliveryCenter>

    public init(center: UNUserNotificationCenter = .current()) {
        self.scheduler = LocalNotificationDeliveryScheduler(center: UserNotificationDeliveryCenter(center: center))
    }

    public func replaceScheduledNotifications(with requests: [LocalNotificationRequest]) async throws {
        try await scheduler.replaceScheduledNotifications(with: requests)
    }
}

private struct UserNotificationDeliveryCenter: LocalNotificationDeliveryCenter, @unchecked Sendable {
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter) {
        self.center = center
    }

    func pendingNotificationIdentifiers() async -> [String] {
        await center.pendingNotificationRequests().map(\.identifier)
    }

    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func requestAuthorization() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func add(_ notification: ScheduledLocalNotification) async throws {
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default

        var components = DateComponents()
        components.day = notification.day
        components.hour = notification.hour
        components.minute = notification.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: notification.repeatsMonthly)
        let request = UNNotificationRequest(identifier: notification.id, content: content, trigger: trigger)
        try await center.add(request)
    }
}
#endif
