import Foundation

public enum SampleData {
    public static let referenceDate = Date(timeIntervalSince1970: 1_704_067_200)

    public static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }()

    public static let cashFlow = CashFlow(
        monthlyIncome: 10_500,
        fixedExpenses: 2_800,
        variableExpenses: 0,
        emergencyReserveContribution: 0,
        updatedAt: referenceDate
    )

    public static let debts: [Debt] = [
        Debt(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "Chase Card",
            type: .creditCard,
            balance: 18_450,
            originalBalance: 27_000,
            apr: 19.24,
            minimumPayment: 450,
            dueDay: 20,
            priority: 1,
            createdAt: referenceDate,
            updatedAt: referenceDate
        ),
        Debt(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "Personal Loan",
            type: .personalLoan,
            balance: 24_000,
            originalBalance: 30_000,
            apr: 10.49,
            minimumPayment: 700,
            dueDay: 28,
            priority: 2,
            createdAt: referenceDate,
            updatedAt: referenceDate
        ),
        Debt(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            name: "Friend Loan",
            type: .friendLoan,
            balance: 26_000,
            originalBalance: 30_000,
            apr: 0,
            minimumPayment: 500,
            dueDay: 15,
            priority: 3,
            createdAt: referenceDate,
            updatedAt: referenceDate
        )
    ]

    public static let milestones: [Milestone] = [
        Milestone(title: "milestones.firstPayment.title", subtitle: "milestones.firstPayment.subtitle", dateText: "milestones.status.completed", status: .completed),
        Milestone(title: "milestones.paid25.title", subtitle: "milestones.paid25.subtitle", dateText: "milestones.status.completed", status: .completed),
        Milestone(title: "milestones.paid50.title", subtitle: "milestones.paid50.subtitle", dateText: "milestones.status.current", status: .current),
        Milestone(title: "milestones.paid75.title", subtitle: "milestones.paid75.subtitle", dateText: "milestones.status.locked", status: .locked),
        Milestone(title: "milestones.debtFree.title", subtitle: "milestones.debtFree.subtitle", dateText: "milestones.status.locked", status: .locked)
    ]
}
