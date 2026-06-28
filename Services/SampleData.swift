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
        Milestone(title: "First Payment Made", subtitle: "Completed", dateText: "Jan 15, 2024", status: .completed),
        Milestone(title: "Paid Off 25%", subtitle: "Completed", dateText: "Apr 10, 2024", status: .completed),
        Milestone(title: "Halfway There! 🎉", subtitle: "50% of debt paid off", dateText: "Est. Aug 2024", status: .current),
        Milestone(title: "75% Paid Off", subtitle: "", dateText: "Est. Dec 2024", status: .locked),
        Milestone(title: "Debt Free! 🎊", subtitle: "", dateText: "Est. Feb 2026", status: .locked)
    ]
}
