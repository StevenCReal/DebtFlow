import SwiftUI
import Testing
@testable import DebtFlow

@MainActor
@Suite("App shell")
struct AppShellTests {
    @Test
    func rootTabsMatchRequiredNavigation() {
        #expect(DebtFlowTab.allCases == [.dashboard, .plan, .milestones, .accounts, .profile])
        #expect(DebtFlowTab.dashboard.systemImage == "house.fill")
        #expect(DebtFlowTab.plan.systemImage == "list.bullet.clipboard.fill")
        #expect(DebtFlowTab.milestones.systemImage == "trophy.fill")
        #expect(DebtFlowTab.accounts.systemImage == "creditcard.fill")
        #expect(DebtFlowTab.profile.systemImage == "person.crop.circle.fill")
    }

    @Test
    func appShellViewsCanBeInstantiated() {
        _ = DebtFlowApp()
        _ = AppRootView(showOnboarding: true)
        _ = AppRootView(showOnboarding: false)
        _ = OnboardingView {}
        _ = DashboardView()
        _ = PlanView()
        _ = SimulationView()
        _ = PaymentEntryView()
        _ = PaymentStatusBadge(status: .dueSoon)
        _ = QuickPaymentSheet(
            viewModel: PaymentRecordingViewModel(debts: SampleData.debts, payments: []),
            recommendations: RepaymentPlanner.createPlan(debts: SampleData.debts, cashFlow: SampleData.cashFlow, strategy: .avalanche).recommendations
        )
        _ = ScenarioComparisonView(results: ScenarioComparisonService.compare(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            strategy: .avalanche
        ))
        _ = MonthlyReviewView(viewModel: MonthlyReviewViewModel(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            payments: [],
            selectedStrategy: .avalanche
        ))
        _ = MilestonesView()
        _ = ProfileView()
        _ = ProfileInfoDetailView(sheet: .privacy)
        _ = ProfileInfoDetailView(sheet: .disclaimer)
        _ = CashFlowView()
        _ = AccountsView()
        _ = DebtFormView(state: .add) { _ in }
        _ = RootTabView()
        for tab in DebtFlowTab.allCases {
            _ = PlaceholderTabView(tab: tab)
        }

        #expect(DebtFlowTab.allCases.count == 5)
    }
}
