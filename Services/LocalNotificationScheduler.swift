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

#if canImport(UserNotifications)
import UserNotifications

public struct UserNotificationsLocalScheduler: LocalNotificationScheduling, @unchecked Sendable {
    private let center: UNUserNotificationCenter

    public init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    public func replaceScheduledNotifications(with requests: [LocalNotificationRequest]) async throws {
        let pendingRequests = await center.pendingNotificationRequests()
        let existingDebtFlowIdentifiers = pendingRequests
            .map(\.identifier)
            .filter(LocalNotificationIdentifier.isDebtFlowIdentifier)
        center.removePendingNotificationRequests(withIdentifiers: existingDebtFlowIdentifiers)

        guard !requests.isEmpty else { return }

        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        guard granted else { return }

        for request in requests {
            let content = UNMutableNotificationContent()
            content.title = String(localized: String.LocalizationValue(request.titleKey))
            content.body = String(localized: String.LocalizationValue(request.bodyKey))
            content.sound = .default

            var components = DateComponents()
            components.day = request.day
            components.hour = request.hour
            components.minute = request.minute

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: request.repeatsMonthly)
            let notificationRequest = UNNotificationRequest(identifier: request.id, content: content, trigger: trigger)
            try await center.add(notificationRequest)
        }
    }
}
#endif
