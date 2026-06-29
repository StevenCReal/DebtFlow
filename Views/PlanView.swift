import SwiftUI

public struct PlanView: View {
    @State private var viewModel: PlanViewModel
    @State private var isShowingSimulation = false
    @State private var isRecordingPayment = false
    @State private var isShowingQuickPayment = false
    @State private var isShowingScenarioComparison = false
    private let currencyCode: String
    private let payments: [Payment]
    private let simulationScenario: SimulationScenario?
    private let onStrategyChanged: (RepaymentStrategy) -> Void
    private let onPaymentRecorded: ([Debt], [Payment]) -> Void
    private let onSimulationScenarioChanged: (SimulationScenario) -> Void
    private let onMonthlyReview: () -> Void

    public init(
        viewModel: PlanViewModel = PlanViewModel(),
        currencyCode: String = "USD",
        payments: [Payment] = [],
        simulationScenario: SimulationScenario? = nil,
        onStrategyChanged: @escaping (RepaymentStrategy) -> Void = { _ in },
        onPaymentRecorded: @escaping ([Debt], [Payment]) -> Void = { _, _ in },
        onSimulationScenarioChanged: @escaping (SimulationScenario) -> Void = { _ in },
        onMonthlyReview: @escaping () -> Void = {}
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.currencyCode = currencyCode
        self.payments = payments
        self.simulationScenario = simulationScenario
        self.onStrategyChanged = onStrategyChanged
        self.onPaymentRecorded = onPaymentRecorded
        self.onSimulationScenarioChanged = onSimulationScenarioChanged
        self.onMonthlyReview = onMonthlyReview
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                header
                strategyPicker
                strategyExplanation
                underfundedNotice
                recommendations
                summary
                assumptions
                actions
            }
            .padding(20)
        }
        .debtFlowTabScrollPadding()
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("tab.plan")
        .debtFlowNavigationTitleDisplayMode()
        .sheet(isPresented: $isShowingSimulation) {
            SimulationView(
                viewModel: SimulationViewModel(
                    debts: viewModel.debts,
                    cashFlow: viewModel.cashFlow,
                    strategy: simulationScenario?.strategy ?? viewModel.selectedStrategy,
                    extraMonthlyPaymentAdjustment: simulationScenario?.extraMonthlyPaymentAdjustment ?? 0,
                    emergencyReserveContribution: simulationScenario?.emergencyReserveContribution
                ),
                currencyCode: currencyCode
            ) { scenario in
                onSimulationScenarioChanged(scenario)
            }
        }
        .sheet(isPresented: $isRecordingPayment) {
            PaymentEntryView(
                viewModel: PaymentRecordingViewModel(debts: viewModel.debts, payments: payments),
                currencyCode: currencyCode
            ) { debts, payments in
                viewModel.updateDebts(debts)
                onPaymentRecorded(debts, payments)
            }
        }
        .sheet(isPresented: $isShowingQuickPayment) {
            QuickPaymentSheet(
                viewModel: PaymentRecordingViewModel(debts: viewModel.debts, payments: payments),
                recommendations: viewModel.plan.recommendations,
                currencyCode: currencyCode
            ) { debts, payments in
                viewModel.updateDebts(debts)
                onPaymentRecorded(debts, payments)
            }
        }
        .sheet(isPresented: $isShowingScenarioComparison) {
            ScenarioComparisonView(
                results: ScenarioComparisonService.compare(
                    debts: viewModel.debts,
                    cashFlow: viewModel.cashFlow,
                    strategy: viewModel.selectedStrategy,
                    customScenario: simulationScenario
                ),
                currencyCode: currencyCode
            )
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("plan.title")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)

            Text("plan.subtitle")
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var strategyPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader("plan.strategy.title")
            Picker("plan.strategy.title", selection: Binding(
                get: { viewModel.selectedStrategy },
                set: { strategy in
                    viewModel.updateStrategy(strategy)
                    onStrategyChanged(strategy)
                }
            )) {
                ForEach(RepaymentStrategy.allCases, id: \.self) { strategy in
                    Text(strategy.localizedKey).tag(strategy)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var strategyExplanation: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("plan.strategy.explanation.title", subtitle: strategyDescriptionKey)

            if let focus = strategyFocusDebtName {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "scope")
                        .foregroundStyle(DebtFlowColors.primaryPurple)
                        .frame(width: 28, height: 28)
                        .background(DebtFlowColors.softPurple.opacity(0.18), in: Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text("plan.strategy.focus")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(DebtFlowColors.mutedText)
                        Text(focus)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(DebtFlowColors.deepNavy)
                    }
                    Spacer(minLength: 0)
                }
            }

            Text("plan.strategy.sameFocusNote")
                .font(.footnote)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.softPurple.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    @ViewBuilder
    private var underfundedNotice: some View {
        if viewModel.plan.underfunded {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(DebtFlowColors.coral)
                VStack(alignment: .leading, spacing: 4) {
                    Text("plan.underfunded.title")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(DebtFlowColors.deepNavy)
                    Text("plan.underfunded.message")
                        .font(.subheadline)
                        .foregroundStyle(DebtFlowColors.mutedText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(DebtFlowSpacing.cardPadding)
            .background(DebtFlowColors.coral.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        }
    }

    private var recommendations: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("plan.recommendations.title", subtitle: "plan.recommendations.subtitle")

            if viewModel.plan.recommendations.isEmpty {
                EmptyStateView(iconName: "checkmark.seal.fill", title: "plan.empty.title", message: "plan.empty.message")
            } else {
                ForEach(viewModel.plan.recommendations) { recommendation in
                    RecommendationCard(
                        title: LocalizedStringKey(recommendation.debtName),
                        amount: currency(recommendation.recommendedPayment),
                        detail: recommendationDetail(for: recommendation),
                        iconName: recommendation.extraPayment > 0 ? "arrow.down.circle.fill" : "checkmark.circle.fill",
                        tint: recommendation.extraPayment > 0 ? DebtFlowColors.coral : DebtFlowColors.mint
                    )
                }
            }
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("plan.summary.title")
            HStack(spacing: 12) {
                FormRow(label: "plan.summary.minimum", value: currency(viewModel.plan.minimumDue))
                FormRow(label: "plan.summary.extra", value: currency(viewModel.plan.extraToPay))
                FormRow(label: "plan.summary.total", value: currency(viewModel.totalRecommendedPayment))
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var assumptions: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("plan.assumptions.title", subtitle: "plan.assumptions.subtitle")
            HStack(spacing: 12) {
                FormRow(label: "plan.assumptions.available", value: currency(viewModel.plan.availableToPay))
                FormRow(label: "plan.assumptions.minimum", value: currency(viewModel.plan.minimumDue))
                FormRow(label: "plan.assumptions.extra", value: currency(viewModel.plan.extraToPay))
            }
            HStack(spacing: 12) {
                FormRow(label: "plan.assumptions.strategy", value: String(localized: viewModel.selectedStrategy.stringResource))
                FormRow(label: "plan.assumptions.debts", value: "\(viewModel.plan.recommendations.count)")
                FormRow(label: "plan.assumptions.timeline", value: "\(viewModel.plan.projectedPayoffMonths)")
            }
            Text("plan.assumptions.disclaimer")
                .font(.footnote)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("plan.actions.title")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                actionButton("plan.actions.simulate", iconName: "slider.horizontal.3") {
                    isShowingSimulation = true
                }
                actionButton("quickPayment.plan.action", iconName: "bolt.circle") {
                    isShowingQuickPayment = true
                }
                actionButton("scenario.plan.action", iconName: "rectangle.3.group") {
                    isShowingScenarioComparison = true
                }
                actionButton("plan.actions.record", iconName: "plus.circle") {
                    isRecordingPayment = true
                }
                actionButton("monthlyReview.plan.action", iconName: "arrow.triangle.2.circlepath") {
                    onMonthlyReview()
                }
            }
        }
    }

    private func actionButton(_ title: LocalizedStringKey, iconName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: iconName)
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(DebtFlowColors.primaryPurple)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(DebtFlowColors.softPurple.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func recommendationDetail(for recommendation: PaymentRecommendation) -> LocalizedStringKey {
        if recommendation.extraPayment > 0 {
            return LocalizedStringKey("plan.recommendation.extra")
        }
        return LocalizedStringKey("plan.recommendation.minimum")
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }

    private var strategyDescriptionKey: LocalizedStringKey {
        switch viewModel.selectedStrategy {
        case .avalanche:
            "strategy.avalanche.description"
        case .snowball:
            "strategy.snowball.description"
        case .customPriority:
            "strategy.customPriority.description"
        }
    }

    private var strategyFocusDebtName: String? {
        viewModel.plan.recommendations.max { $0.extraPayment < $1.extraPayment }?.debtName
    }
}

public extension RepaymentStrategy {
    var localizedKey: LocalizedStringKey {
        switch self {
        case .avalanche: "strategy.avalanche"
        case .snowball: "strategy.snowball"
        case .customPriority: "strategy.customPriority"
        }
    }

    var stringResource: LocalizedStringResource {
        switch self {
        case .avalanche: "strategy.avalanche"
        case .snowball: "strategy.snowball"
        case .customPriority: "strategy.customPriority"
        }
    }
}
