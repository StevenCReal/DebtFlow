import Foundation

public struct Debt: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    public var type: DebtType
    public var balance: Double
    public var originalBalance: Double
    public var apr: Double
    public var minimumPayment: Double
    public var dueDay: Int
    public var priority: Int?
    public var isActive: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        type: DebtType,
        balance: Double,
        originalBalance: Double,
        apr: Double,
        minimumPayment: Double,
        dueDay: Int,
        priority: Int? = nil,
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.balance = balance
        self.originalBalance = originalBalance
        self.apr = apr
        self.minimumPayment = minimumPayment
        self.dueDay = dueDay
        self.priority = priority
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public enum DebtType: String, Codable, CaseIterable, Sendable {
    case creditCard
    case personalLoan
    case studentLoan
    case autoLoan
    case friendLoan
    case mortgage
    case other
}

public struct CashFlow: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var monthlyIncome: Double
    public var fixedExpenses: Double
    public var variableExpenses: Double
    public var emergencyReserveContribution: Double
    public var updatedAt: Date

    public var availableForDebtPayment: Double {
        monthlyIncome - fixedExpenses - variableExpenses - emergencyReserveContribution
    }

    public init(
        id: UUID = UUID(),
        monthlyIncome: Double,
        fixedExpenses: Double,
        variableExpenses: Double,
        emergencyReserveContribution: Double,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.monthlyIncome = monthlyIncome
        self.fixedExpenses = fixedExpenses
        self.variableExpenses = variableExpenses
        self.emergencyReserveContribution = emergencyReserveContribution
        self.updatedAt = updatedAt
    }
}

public enum RepaymentStrategy: String, Codable, CaseIterable, Sendable {
    case avalanche
    case snowball
    case customPriority
}

public struct Payment: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var debtId: UUID
    public var amount: Double
    public var date: Date
    public var note: String
    public var paymentType: PaymentType

    public init(
        id: UUID = UUID(),
        debtId: UUID,
        amount: Double,
        date: Date = Date(),
        note: String = "",
        paymentType: PaymentType
    ) {
        self.id = id
        self.debtId = debtId
        self.amount = amount
        self.date = date
        self.note = note
        self.paymentType = paymentType
    }
}

public enum PaymentType: String, Codable, CaseIterable, Sendable {
    case minimum
    case extra
    case custom
}

public struct PaymentRecommendation: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID { debtId }
    public var debtId: UUID
    public var debtName: String
    public var recommendedPayment: Double
    public var minimumPayment: Double
    public var extraPayment: Double
    public var reason: String

    public init(
        debtId: UUID,
        debtName: String,
        recommendedPayment: Double,
        minimumPayment: Double,
        extraPayment: Double,
        reason: String
    ) {
        self.debtId = debtId
        self.debtName = debtName
        self.recommendedPayment = recommendedPayment
        self.minimumPayment = minimumPayment
        self.extraPayment = extraPayment
        self.reason = reason
    }
}

public struct SimulationScenario: Codable, Equatable, Sendable {
    public var strategy: RepaymentStrategy
    public var extraMonthlyPaymentAdjustment: Double
    public var emergencyReserveContribution: Double

    public init(
        strategy: RepaymentStrategy,
        extraMonthlyPaymentAdjustment: Double,
        emergencyReserveContribution: Double
    ) {
        self.strategy = strategy
        self.extraMonthlyPaymentAdjustment = extraMonthlyPaymentAdjustment
        self.emergencyReserveContribution = emergencyReserveContribution
    }
}

public struct Milestone: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var subtitle: String
    public var dateText: String
    public var status: MilestoneStatus

    public init(id: UUID = UUID(), title: String, subtitle: String, dateText: String, status: MilestoneStatus) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.dateText = dateText
        self.status = status
    }
}

public enum MilestoneStatus: String, Codable, CaseIterable, Sendable {
    case completed
    case current
    case locked
}

public struct UserPreferences: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var currencyCode: String
    public var selectedStrategy: RepaymentStrategy
    public var notificationsEnabled: Bool
    public var dueDateReminderEnabled: Bool
    public var monthlyReviewReminderEnabled: Bool
    public var paymentReminderEnabled: Bool
    public var languageCode: String?
    public var hasCompletedOnboarding: Bool
    public var lastSimulationScenario: SimulationScenario?

    public init(
        id: UUID = UUID(),
        currencyCode: String,
        selectedStrategy: RepaymentStrategy,
        notificationsEnabled: Bool,
        dueDateReminderEnabled: Bool,
        monthlyReviewReminderEnabled: Bool,
        paymentReminderEnabled: Bool,
        languageCode: String? = nil,
        hasCompletedOnboarding: Bool = false,
        lastSimulationScenario: SimulationScenario? = nil
    ) {
        self.id = id
        self.currencyCode = currencyCode
        self.selectedStrategy = selectedStrategy
        self.notificationsEnabled = notificationsEnabled
        self.dueDateReminderEnabled = dueDateReminderEnabled
        self.monthlyReviewReminderEnabled = monthlyReviewReminderEnabled
        self.paymentReminderEnabled = paymentReminderEnabled
        self.languageCode = languageCode
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.lastSimulationScenario = lastSimulationScenario
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case currencyCode
        case selectedStrategy
        case notificationsEnabled
        case dueDateReminderEnabled
        case monthlyReviewReminderEnabled
        case paymentReminderEnabled
        case languageCode
        case hasCompletedOnboarding
        case lastSimulationScenario
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        currencyCode = try container.decode(String.self, forKey: .currencyCode)
        selectedStrategy = try container.decode(RepaymentStrategy.self, forKey: .selectedStrategy)
        notificationsEnabled = try container.decode(Bool.self, forKey: .notificationsEnabled)
        dueDateReminderEnabled = try container.decode(Bool.self, forKey: .dueDateReminderEnabled)
        monthlyReviewReminderEnabled = try container.decode(Bool.self, forKey: .monthlyReviewReminderEnabled)
        paymentReminderEnabled = try container.decode(Bool.self, forKey: .paymentReminderEnabled)
        languageCode = try container.decodeIfPresent(String.self, forKey: .languageCode)
        hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? false
        lastSimulationScenario = try container.decodeIfPresent(SimulationScenario.self, forKey: .lastSimulationScenario)
    }
}
