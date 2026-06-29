import Foundation

public protocol DebtStoring {
    func loadDebts() throws -> [Debt]
    func saveDebts(_ debts: [Debt]) throws
}

public protocol CashFlowStoring {
    func loadCashFlow() throws -> CashFlow?
    func saveCashFlow(_ cashFlow: CashFlow) throws
}

public protocol PaymentStoring {
    func loadPayments() throws -> [Payment]
    func savePayments(_ payments: [Payment]) throws
}

public protocol UserPreferencesStoring {
    func loadUserPreferences() throws -> UserPreferences?
    func saveUserPreferences(_ preferences: UserPreferences) throws
}

public protocol MonthlyReviewStoring {
    func loadMonthlyReviews() throws -> [MonthlyReview]
    func saveMonthlyReviews(_ reviews: [MonthlyReview]) throws
}

public struct DebtStore: DebtStoring {
    private let store: JSONFileStore<[Debt]>

    public init(directoryURL: URL) {
        self.store = JSONFileStore(fileName: "debts.json", directoryURL: directoryURL)
    }

    public func loadDebts() throws -> [Debt] {
        try store.load(default: [])
    }

    public func saveDebts(_ debts: [Debt]) throws {
        try store.save(debts)
    }
}

public struct CashFlowStore: CashFlowStoring {
    private let store: JSONFileStore<CashFlow?>

    public init(directoryURL: URL) {
        self.store = JSONFileStore(fileName: "cash-flow.json", directoryURL: directoryURL)
    }

    public func loadCashFlow() throws -> CashFlow? {
        try store.load(default: nil)
    }

    public func saveCashFlow(_ cashFlow: CashFlow) throws {
        try store.save(cashFlow)
    }
}

public struct PaymentStore: PaymentStoring {
    private let store: JSONFileStore<[Payment]>

    public init(directoryURL: URL) {
        self.store = JSONFileStore(fileName: "payments.json", directoryURL: directoryURL)
    }

    public func loadPayments() throws -> [Payment] {
        try store.load(default: [])
    }

    public func savePayments(_ payments: [Payment]) throws {
        try store.save(payments)
    }
}

public struct UserPreferencesStore: UserPreferencesStoring {
    private let store: JSONFileStore<UserPreferences?>

    public init(directoryURL: URL) {
        self.store = JSONFileStore(fileName: "user-preferences.json", directoryURL: directoryURL)
    }

    public func loadUserPreferences() throws -> UserPreferences? {
        try store.load(default: nil)
    }

    public func saveUserPreferences(_ preferences: UserPreferences) throws {
        try store.save(preferences)
    }
}

public struct MonthlyReviewStore: MonthlyReviewStoring {
    private let store: JSONFileStore<[MonthlyReview]>

    public init(directoryURL: URL) {
        self.store = JSONFileStore(fileName: "monthly-reviews.json", directoryURL: directoryURL)
    }

    public func loadMonthlyReviews() throws -> [MonthlyReview] {
        try store.load(default: [])
    }

    public func saveMonthlyReviews(_ reviews: [MonthlyReview]) throws {
        try store.save(reviews)
    }
}

public struct LocalPersistenceContainer {
    public let debtStore: DebtStore
    public let cashFlowStore: CashFlowStore
    public let paymentStore: PaymentStore
    public let userPreferencesStore: UserPreferencesStore
    public let monthlyReviewStore: MonthlyReviewStore

    public init(directoryURL: URL) {
        self.debtStore = DebtStore(directoryURL: directoryURL)
        self.cashFlowStore = CashFlowStore(directoryURL: directoryURL)
        self.paymentStore = PaymentStore(directoryURL: directoryURL)
        self.userPreferencesStore = UserPreferencesStore(directoryURL: directoryURL)
        self.monthlyReviewStore = MonthlyReviewStore(directoryURL: directoryURL)
    }

    public static func appContainer(fileManager: FileManager = .default) -> LocalPersistenceContainer {
        let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return LocalPersistenceContainer(directoryURL: baseURL.appendingPathComponent("DebtFlow", isDirectory: true))
    }
}
