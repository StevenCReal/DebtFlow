import SwiftUI

public struct CashFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CashFlowViewModel
    @State private var monthlyIncome: Double
    @State private var fixedExpenses: Double
    @State private var variableExpenses: Double
    @State private var emergencyReserveContribution: Double
    @State private var errorMessage: String?
    private let onSave: (CashFlow) -> Void

    public init(viewModel: CashFlowViewModel = CashFlowViewModel(), onSave: @escaping (CashFlow) -> Void = { _ in }) {
        let cashFlow = viewModel.cashFlow
        self._viewModel = State(initialValue: viewModel)
        self._monthlyIncome = State(initialValue: cashFlow.monthlyIncome)
        self._fixedExpenses = State(initialValue: cashFlow.fixedExpenses)
        self._variableExpenses = State(initialValue: cashFlow.variableExpenses)
        self._emergencyReserveContribution = State(initialValue: cashFlow.emergencyReserveContribution)
        self.onSave = onSave
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    summary
                    formCard
                    explanation
                }
                .padding(20)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle("cashFlow.title")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cashFlow.cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("cashFlow.save") {
                        save()
                    }
                }
            }
            .alert("cashFlow.error.title", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("cashFlow.error.dismiss", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var summary: some View {
        GradientSummaryCard(
            title: "cashFlow.available.title",
            value: DebtFlowFormatters.currency(availablePayment),
            subtitle: "cashFlow.available.subtitle",
            progress: availableProgress
        )
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("cashFlow.form.title", subtitle: "cashFlow.form.subtitle")

            numericField("cashFlow.income", value: $monthlyIncome, iconName: "banknote.fill", tint: DebtFlowColors.mint)
            numericField("cashFlow.fixedExpenses", value: $fixedExpenses, iconName: "house.fill", tint: DebtFlowColors.primaryPurple)
            numericField("cashFlow.variableExpenses", value: $variableExpenses, iconName: "cart.fill", tint: DebtFlowColors.coral)
            numericField("cashFlow.reserve", value: $emergencyReserveContribution, iconName: "shield.fill", tint: DebtFlowColors.mint)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var explanation: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(DebtFlowColors.primaryPurple)
            Text("cashFlow.note")
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.softPurple.opacity(0.16))
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func numericField(_ label: LocalizedStringKey, value: Binding<Double>, iconName: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.12), in: Circle())

            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DebtFlowColors.deepNavy)

            Spacer()

            TextField(label, value: value, format: .number)
                .debtFlowDecimalKeyboard()
                .multilineTextAlignment(TextAlignment.trailing)
                .frame(maxWidth: 130)
        }
    }

    private var availablePayment: Double {
        monthlyIncome - fixedExpenses - variableExpenses - emergencyReserveContribution
    }

    private var availableProgress: Double {
        guard monthlyIncome > 0 else { return 0 }
        return min(1, max(0, availablePayment / monthlyIncome))
    }

    private func save() {
        do {
            try viewModel.update(
                monthlyIncome: max(0, monthlyIncome),
                fixedExpenses: max(0, fixedExpenses),
                variableExpenses: max(0, variableExpenses),
                emergencyReserveContribution: max(0, emergencyReserveContribution)
            )
            onSave(viewModel.cashFlow)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

extension View {
    @ViewBuilder
    func debtFlowDecimalKeyboard() -> some View {
        #if os(iOS)
        keyboardType(.decimalPad)
        #else
        self
        #endif
    }
}
