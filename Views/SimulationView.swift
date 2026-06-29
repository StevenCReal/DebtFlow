import SwiftUI

public struct SimulationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: SimulationViewModel
    private let currencyCode: String
    private let onScenarioChanged: (SimulationScenario) -> Void

    public init(
        viewModel: SimulationViewModel = SimulationViewModel(),
        currencyCode: String = "USD",
        onScenarioChanged: @escaping (SimulationScenario) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.currencyCode = currencyCode
        self.onScenarioChanged = onScenarioChanged
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    header
                    controls
                    projectionSummary
                    differenceSummary
                }
                .padding(20)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle("simulation.title")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("simulation.done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("simulation.headline")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)
            Text("simulation.subtitle")
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("simulation.controls.title")

            VStack(alignment: .leading, spacing: 10) {
                FormRow(label: "simulation.extraPayment", value: currency(viewModel.extraMonthlyPaymentAdjustment))
                Slider(
                    value: Binding(
                        get: { viewModel.extraMonthlyPaymentAdjustment },
                        set: { value in
                            viewModel.update(extraMonthlyPaymentAdjustment: value)
                            persistScenario()
                        }
                    ),
                    in: -2_000...3_000,
                    step: 100
                )
            }

            VStack(alignment: .leading, spacing: 10) {
                FormRow(label: "simulation.reserve", value: currency(viewModel.emergencyReserveContribution))
                Slider(
                    value: Binding(
                        get: { viewModel.emergencyReserveContribution },
                        set: { value in
                            viewModel.update(emergencyReserveContribution: value)
                            persistScenario()
                        }
                    ),
                    in: 0...3_000,
                    step: 100
                )
            }

            Picker("simulation.strategy", selection: Binding(
                get: { viewModel.strategy },
                set: { strategy in
                    viewModel.update(strategy: strategy)
                    persistScenario()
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

    private var projectionSummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("simulation.projected.title", subtitle: "simulation.projected.subtitle")
            HStack(spacing: 12) {
                FormRow(label: "simulation.months", value: "\(viewModel.simulatedPlan.projectedPayoffMonths)")
                FormRow(label: "simulation.interest", value: currency(viewModel.simulatedPlan.estimatedInterest))
                FormRow(label: "simulation.available", value: currency(viewModel.simulatedPlan.availableToPay))
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var differenceSummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("simulation.difference.title")
            HStack(spacing: 12) {
                MetricCard(
                    iconName: viewModel.monthsDifference >= 0 ? "clock.arrow.circlepath" : "clock.badge.exclamationmark",
                    title: viewModel.monthsDifference >= 0 ? "simulation.monthsSaved" : "simulation.monthsDelayed",
                    value: "\(abs(viewModel.monthsDifference))",
                    tint: viewModel.monthsDifference >= 0 ? DebtFlowColors.mint : DebtFlowColors.coral
                )
                MetricCard(
                    iconName: "sparkles",
                    title: "simulation.interestDifference",
                    value: currency(viewModel.estimatedInterestDifference),
                    tint: viewModel.estimatedInterestDifference >= 0 ? DebtFlowColors.mint : DebtFlowColors.coral
                )
            }
            Text("simulation.disclaimer")
                .font(.footnote)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }

    private func persistScenario() {
        onScenarioChanged(viewModel.scenario)
    }
}
