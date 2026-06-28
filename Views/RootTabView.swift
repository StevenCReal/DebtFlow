import SwiftUI

public enum DebtFlowTab: String, CaseIterable, Identifiable {
    case dashboard
    case plan
    case milestones
    case accounts
    case profile

    public var id: String { rawValue }

    public var titleKey: LocalizedStringKey {
        switch self {
        case .dashboard: "tab.dashboard"
        case .plan: "tab.plan"
        case .milestones: "tab.milestones"
        case .accounts: "tab.accounts"
        case .profile: "tab.profile"
        }
    }

    public var systemImage: String {
        switch self {
        case .dashboard: "house.fill"
        case .plan: "list.bullet.clipboard.fill"
        case .milestones: "trophy.fill"
        case .accounts: "creditcard.fill"
        case .profile: "person.crop.circle.fill"
        }
    }
}

public struct RootTabView: View {
    @State private var selection: DebtFlowTab

    public init(selection: DebtFlowTab = .dashboard) {
        self.selection = selection
    }

    public var body: some View {
        TabView(selection: $selection) {
            ForEach(DebtFlowTab.allCases) { tab in
                NavigationStack {
                    tabContent(for: tab)
                }
                .tabItem {
                    Label(tab.titleKey, systemImage: tab.systemImage)
                }
                .tag(tab)
            }
        }
        .tint(DebtFlowColors.primaryPurple)
    }
}

private extension RootTabView {
    @ViewBuilder
    func tabContent(for tab: DebtFlowTab) -> some View {
        switch tab {
        case .dashboard:
            DashboardView()
        case .plan:
            PlanView()
        case .accounts:
            AccountsView()
        case .milestones:
            MilestonesView()
        case .profile:
            PlaceholderTabView(tab: tab)
                .navigationTitle(tab.titleKey)
                .debtFlowNavigationTitleDisplayMode()
        }
    }
}

extension View {
    @ViewBuilder
    func debtFlowNavigationTitleDisplayMode() -> some View {
        #if os(iOS)
        navigationBarTitleDisplayMode(.large)
        #else
        self
        #endif
    }
}

public struct PlaceholderTabView: View {
    private let tab: DebtFlowTab

    public init(tab: DebtFlowTab) {
        self.tab = tab
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                SectionHeader(tab.titleKey, subtitle: subtitleKey)

                EmptyStateView(
                    iconName: tab.systemImage,
                    title: placeholderTitleKey,
                    message: placeholderMessageKey
                )

                placeholderPreview
            }
            .padding(20)
        }
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
    }

    @ViewBuilder
    private var placeholderPreview: some View {
        switch tab {
        case .dashboard:
            GradientSummaryCard(
                title: "placeholder.totalDebt",
                value: "$68,450",
                subtitle: "placeholder.progress",
                progress: 0.32
            )
        case .plan:
            RecommendationCard(
                title: "placeholder.recommendation",
                amount: "$4,500",
                detail: "placeholder.reason",
                iconName: "arrow.down.circle.fill",
                tint: DebtFlowColors.coral
            )
        case .milestones:
            MilestoneTimelineView(milestones: SampleData.milestones)
        case .accounts:
            DebtCard(
                name: "Chase Card",
                type: "debtType.creditCard",
                balance: "$18,450",
                apr: "19.24%",
                aprLabel: "label.apr",
                minimumPayment: "$450",
                minimumPaymentLabel: "label.minimumPayment",
                dueDay: "20",
                dueDayLabel: "label.dueDay",
                progress: 0.32
            )
        case .profile:
            MetricCard(
                iconName: "lock.shield.fill",
                title: "placeholder.localOnly",
                value: "DebtFlow",
                tint: DebtFlowColors.mint
            )
        }
    }

    private var subtitleKey: LocalizedStringKey {
        switch tab {
        case .dashboard: "placeholder.dashboard.subtitle"
        case .plan: "placeholder.plan.subtitle"
        case .milestones: "placeholder.milestones.subtitle"
        case .accounts: "placeholder.accounts.subtitle"
        case .profile: "placeholder.profile.subtitle"
        }
    }

    private var placeholderTitleKey: LocalizedStringKey {
        switch tab {
        case .dashboard: "placeholder.dashboard.title"
        case .plan: "placeholder.plan.title"
        case .milestones: "placeholder.milestones.title"
        case .accounts: "placeholder.accounts.title"
        case .profile: "placeholder.profile.title"
        }
    }

    private var placeholderMessageKey: LocalizedStringKey {
        switch tab {
        case .dashboard: "placeholder.dashboard.message"
        case .plan: "placeholder.plan.message"
        case .milestones: "placeholder.milestones.message"
        case .accounts: "placeholder.accounts.message"
        case .profile: "placeholder.profile.message"
        }
    }
}
