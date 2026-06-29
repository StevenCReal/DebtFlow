import SwiftUI

public struct DashboardView: View {
    @State private var isEditingCashFlow = false
    private let viewModel: DashboardViewModel
    private let currencyCode: String
    private let onCashFlowSaved: (CashFlow) -> Void
    private let onViewPlan: () -> Void
    private let onMonthlyReview: () -> Void

    public init(
        viewModel: DashboardViewModel = DashboardViewModel(),
        currencyCode: String = "USD",
        onCashFlowSaved: @escaping (CashFlow) -> Void = { _ in },
        onViewPlan: @escaping () -> Void = {},
        onMonthlyReview: @escaping () -> Void = {}
    ) {
        self.viewModel = viewModel
        self.currencyCode = currencyCode
        self.onCashFlowSaved = onCashFlowSaved
        self.onViewPlan = onViewPlan
        self.onMonthlyReview = onMonthlyReview
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                header
                summaryCard
                metricsGrid
                motivationCard
                monthlyReviewCard
                cashFlowSnapshot
                recentActivity
            }
            .padding(20)
        }
        .debtFlowTabScrollPadding()
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("tab.dashboard")
        .debtFlowNavigationTitleDisplayMode()
        .sheet(isPresented: $isEditingCashFlow) {
            CashFlowView(viewModel: CashFlowViewModel(cashFlow: viewModel.cashFlow)) { cashFlow in
                onCashFlowSaved(cashFlow)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizedStringKey(GreetingService.dashboardGreetingKey()))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.mutedText)

                Text("dashboard.headline")
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(DebtFlowColors.deepNavy)
                    .fixedSize(horizontal: false, vertical: true)

                Text("dashboard.subtitle")
                    .font(.subheadline)
                    .foregroundStyle(DebtFlowColors.mutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Image(systemName: "bell.fill")
                .font(.headline)
                .foregroundStyle(DebtFlowColors.primaryPurple)
                .frame(width: 40, height: 40)
                .background(DebtFlowColors.softPurple.opacity(0.22), in: Circle())
                .accessibilityLabel(Text("dashboard.notifications"))
        }
    }

    private var summaryCard: some View {
        GradientSummaryCard(
            title: "dashboard.totalDebt",
            value: currency(viewModel.totalDebt),
            subtitle: "dashboard.paidOffSummary",
            progress: viewModel.paidOffPercentage
        )
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                iconName: "calendar",
                title: "dashboard.availablePayment",
                value: currency(viewModel.plan.availableToPay),
                tint: DebtFlowColors.primaryPurple
            )
            MetricCard(
                iconName: "clock.fill",
                title: "dashboard.monthsRemaining",
                value: "\(viewModel.plan.projectedPayoffMonths)",
                tint: DebtFlowColors.coral
            )
            MetricCard(
                iconName: "sparkles",
                title: "dashboard.estimatedInterest",
                value: currency(viewModel.plan.estimatedInterest),
                tint: DebtFlowColors.mint
            )
            MetricCard(
                iconName: "chart.line.uptrend.xyaxis",
                title: "dashboard.progress",
                value: DebtFlowFormatters.percent(viewModel.paidOffPercentage),
                tint: DebtFlowColors.primaryPurple
            )
        }
    }

    private var motivationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("dashboard.motivation.title")
            Text("dashboard.motivation.message")
                .font(.body)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onViewPlan) {
                HStack(spacing: 6) {
                    Text("dashboard.viewPlan")
                        .font(.subheadline.weight(.semibold))
                    Image(systemName: "arrow.right")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(DebtFlowColors.primaryPurple)
            }
            .buttonStyle(.plain)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var cashFlowSnapshot: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("dashboard.cashFlow.title", subtitle: "dashboard.cashFlow.subtitle")

            HStack(spacing: 12) {
                FormRow(label: "dashboard.cashFlow.income", value: currency(viewModel.cashFlow.monthlyIncome))
                FormRow(label: "dashboard.cashFlow.expenses", value: currency(totalExpenses))
                FormRow(label: "dashboard.cashFlow.available", value: currency(viewModel.plan.availableToPay))
            }

            PrimaryButton("cashFlow.edit", iconName: "pencil") {
                isEditingCashFlow = true
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var monthlyReviewCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("monthlyReview.dashboard.title", subtitle: "monthlyReview.dashboard.subtitle")
            PrimaryButton("monthlyReview.dashboard.start", iconName: "arrow.triangle.2.circlepath") {
                onMonthlyReview()
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("dashboard.activity.title")

            if let latestReview = viewModel.monthlyReviews.first {
                reviewActivityRow(latestReview)
                ForEach(viewModel.payments.sorted { $0.date > $1.date }.prefix(2)) { payment in
                    paymentActivityRow(payment)
                }
            } else if viewModel.payments.isEmpty {
                activityRow(iconName: "checkmark.circle.fill", title: "dashboard.activity.empty", tint: DebtFlowColors.mint)
                activityRow(iconName: "arrow.triangle.2.circlepath", title: "dashboard.activity.strategy", tint: DebtFlowColors.primaryPurple)
                activityRow(iconName: "trophy.fill", title: "dashboard.activity.milestone", tint: DebtFlowColors.coral)
            } else {
                ForEach(viewModel.payments.sorted { $0.date > $1.date }.prefix(3)) { payment in
                    paymentActivityRow(payment)
                }
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func activityRow(iconName: String, title: LocalizedStringKey, tint: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: iconName)
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.deepNavy)
            Spacer()
        }
    }

    private func paymentActivityRow(_ payment: Payment) -> some View {
        HStack(spacing: 10) {
            Image(systemName: payment.paymentType.iconName)
                .foregroundStyle(DebtFlowColors.mint)
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(debtName(for: payment.debtId))
                    .font(.subheadline)
                    .foregroundStyle(DebtFlowColors.deepNavy)
                Text(currency(payment.amount))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.mutedText)
            }
            Spacer()
        }
    }

    private func reviewActivityRow(_ review: MonthlyReview) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .foregroundStyle(DebtFlowColors.primaryPurple)
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text("monthlyReview.activity.completed")
                    .font(.subheadline)
                    .foregroundStyle(DebtFlowColors.deepNavy)
                Text(String.localizedStringWithFormat(
                    String(localized: "monthlyReview.activity.detail"),
                    review.summary.paymentsRecordedCount,
                    review.summary.debtsUpdatedCount
                ))
                .font(.caption.weight(.semibold))
                .foregroundStyle(DebtFlowColors.mutedText)
            }
            Spacer()
        }
    }

    private var totalExpenses: Double {
        viewModel.cashFlow.fixedExpenses + viewModel.cashFlow.variableExpenses + viewModel.cashFlow.emergencyReserveContribution
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }

    private func debtName(for debtID: UUID) -> String {
        viewModel.debts.first { $0.id == debtID }?.name ?? String(localized: "payment.unknownDebt")
    }
}
