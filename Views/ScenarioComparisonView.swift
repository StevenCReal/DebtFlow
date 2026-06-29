import SwiftUI

public struct ScenarioComparisonView: View {
    @Environment(\.dismiss) private var dismiss
    private let results: [ScenarioComparisonResult]
    private let currencyCode: String

    public init(results: [ScenarioComparisonResult], currencyCode: String = "USD") {
        self.results = results
        self.currencyCode = currencyCode
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    SectionHeader("scenario.title", subtitle: "scenario.subtitle")
                    ForEach(results) { result in
                        scenarioCard(result)
                    }
                    disclaimer
                }
                .padding(20)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle("scenario.navTitle")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("scenario.done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func scenarioCard(_ result: ScenarioComparisonResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: result.kind.iconName)
                    .foregroundStyle(result.kind.tint)
                    .frame(width: 34, height: 34)
                    .background(result.kind.tint.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(result.kind.localizedKey)
                        .font(.headline)
                        .foregroundStyle(DebtFlowColors.deepNavy)
                    Text(result.kind.subtitleKey)
                        .font(.caption)
                        .foregroundStyle(DebtFlowColors.mutedText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()
            }

            HStack(spacing: 12) {
                FormRow(label: "scenario.months", value: "\(result.plan.projectedPayoffMonths)")
                FormRow(label: "scenario.available", value: currency(result.plan.availableToPay))
                FormRow(label: "scenario.interest", value: currency(result.plan.estimatedInterest))
            }

            HStack(spacing: 12) {
                FormRow(label: "scenario.extra", value: currency(result.extraMonthlyPaymentAdjustment))
                FormRow(label: "scenario.reserve", value: currency(result.emergencyReserveContribution))
                FormRow(label: "scenario.minimum", value: currency(result.plan.minimumDue))
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var disclaimer: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(DebtFlowColors.primaryPurple)
            Text("scenario.disclaimer")
                .font(.footnote)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.softPurple.opacity(0.16))
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }
}

public extension ScenarioComparisonKind {
    var localizedKey: LocalizedStringKey {
        switch self {
        case .current: "scenario.current"
        case .conservative: "scenario.conservative"
        case .aggressive: "scenario.aggressive"
        case .custom: "scenario.custom"
        }
    }

    var subtitleKey: LocalizedStringKey {
        switch self {
        case .current: "scenario.current.subtitle"
        case .conservative: "scenario.conservative.subtitle"
        case .aggressive: "scenario.aggressive.subtitle"
        case .custom: "scenario.custom.subtitle"
        }
    }

    var iconName: String {
        switch self {
        case .current: "target"
        case .conservative: "shield.fill"
        case .aggressive: "bolt.fill"
        case .custom: "slider.horizontal.3"
        }
    }

    var tint: Color {
        switch self {
        case .current: DebtFlowColors.primaryPurple
        case .conservative: DebtFlowColors.mint
        case .aggressive: DebtFlowColors.coral
        case .custom: DebtFlowColors.primaryPurple
        }
    }
}
