import SwiftUI

public struct MonthlyReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: MonthlyReviewViewModel
    @State private var step: MonthlyReviewStep = .cashFlow
    @State private var completedReview: MonthlyReview?
    @State private var errorMessage: String?
    private let currencyCode: String
    private let onComplete: (MonthlyReviewCompletionResult) -> Void

    public init(
        viewModel: MonthlyReviewViewModel,
        currencyCode: String = "USD",
        onComplete: @escaping (MonthlyReviewCompletionResult) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.currencyCode = currencyCode
        self.onComplete = onComplete
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    header
                    stepIndicator
                    content
                }
                .padding(20)
                .padding(.bottom, 96)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle("monthlyReview.title")
            .safeAreaInset(edge: .bottom) {
                navigationControls
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                    .background(DebtFlowColors.appBackground)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("monthlyReview.close") {
                        dismiss()
                    }
                }
            }
            .alert("monthlyReview.error.title", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("monthlyReview.error.dismiss", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                Text("monthlyReview.error.message")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("monthlyReview.headline")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)
                .fixedSize(horizontal: false, vertical: true)

            Text("monthlyReview.subtitle")
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var stepIndicator: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(step.titleKey)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DebtFlowColors.deepNavy)
            ProgressBarView(progress: step.progress)
        }
    }

    @ViewBuilder
    private var content: some View {
        if !viewModel.canStartReview {
            EmptyStateView(iconName: "checkmark.seal.fill", title: "monthlyReview.empty.title", message: "monthlyReview.empty.message")
        } else {
            switch step {
            case .cashFlow:
                cashFlowStep
            case .payments:
                paymentsStep
            case .balances:
                balancesStep
            case .summary:
                summaryStep
            }
        }
    }

    private var cashFlowStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("monthlyReview.cashFlow.title", subtitle: "monthlyReview.cashFlow.subtitle")
            numericField("cashFlow.income", value: cashFlowBinding(\.monthlyIncome), iconName: "banknote.fill", tint: DebtFlowColors.mint)
            numericField("cashFlow.fixedExpenses", value: cashFlowBinding(\.fixedExpenses), iconName: "house.fill", tint: DebtFlowColors.primaryPurple)
            numericField("cashFlow.variableExpenses", value: cashFlowBinding(\.variableExpenses), iconName: "cart.fill", tint: DebtFlowColors.coral)
            numericField("cashFlow.reserve", value: cashFlowBinding(\.emergencyReserveContribution), iconName: "shield.fill", tint: DebtFlowColors.mint)
            FormRow(label: "monthlyReview.cashFlow.available", value: currency(viewModel.cashFlow.availableForDebtPayment))
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var paymentsStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("monthlyReview.payments.title", subtitle: "monthlyReview.payments.subtitle")
            ForEach(viewModel.activeDebts) { debt in
                paymentChoiceCard(for: debt)
            }
        }
    }

    private func paymentChoiceCard(for debt: Debt) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(debt.name)
                        .font(.headline)
                        .foregroundStyle(DebtFlowColors.deepNavy)
                    Text(currency(debt.minimumPayment))
                        .font(.caption)
                        .foregroundStyle(DebtFlowColors.mutedText)
                }
                Spacer()
                Text(choiceLabel(for: debt))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.primaryPurple)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                choiceButton("monthlyReview.payment.recommended", selected: isChoice(.recommended, for: debt)) {
                    viewModel.setPaymentChoice(.recommended, for: debt.id)
                }
                choiceButton("monthlyReview.payment.minimum", selected: isChoice(.minimum, for: debt)) {
                    viewModel.setPaymentChoice(.minimum, for: debt.id)
                }
                choiceButton("monthlyReview.payment.notYet", selected: isChoice(.notPaidYet, for: debt)) {
                    viewModel.setPaymentChoice(.notPaidYet, for: debt.id)
                }
                choiceButton("monthlyReview.payment.already", selected: isChoice(.alreadyRecorded, for: debt)) {
                    viewModel.setPaymentChoice(.alreadyRecorded, for: debt.id)
                }
            }

            numericField("monthlyReview.payment.custom", value: customPaymentBinding(for: debt), iconName: "plus.circle.fill", tint: DebtFlowColors.coral)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var balancesStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("monthlyReview.balances.title", subtitle: "monthlyReview.balances.subtitle")
            ForEach(viewModel.activeDebts) { debt in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(debt.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(DebtFlowColors.deepNavy)
                        Spacer()
                        Text(currency(balanceBinding(for: debt).wrappedValue))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(DebtFlowColors.mutedText)
                    }
                    numericField("monthlyReview.balances.current", value: balanceBinding(for: debt), iconName: debt.type.iconName, tint: DebtFlowColors.primaryPurple)
                }
                .padding(DebtFlowSpacing.cardPadding)
                .background(DebtFlowColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
            }
        }
    }

    private var summaryStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let completedReview {
                GradientSummaryCard(
                    title: "monthlyReview.summary.complete",
                    value: "\(completedReview.summary.paymentsRecordedCount)",
                    subtitle: "monthlyReview.summary.completeSubtitle",
                    progress: 1
                )
                summaryRows(for: completedReview.summary)
            } else {
                SectionHeader("monthlyReview.summary.title", subtitle: "monthlyReview.summary.subtitle")
                Text("monthlyReview.summary.ready")
                    .font(.body)
                    .foregroundStyle(DebtFlowColors.mutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func summaryRows(for summary: MonthlyReviewSummary) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FormRow(label: "monthlyReview.summary.payments", value: currency(summary.paymentsRecordedTotal))
            FormRow(label: "monthlyReview.summary.updatedDebts", value: "\(summary.debtsUpdatedCount)")
            FormRow(label: "monthlyReview.summary.available", value: currency(summary.availableToPay))
            FormRow(label: "monthlyReview.summary.months", value: "\(summary.projectedPayoffMonths)")
            if let focus = summary.focusDebtName {
                FormRow(label: "monthlyReview.summary.focus", value: focus)
            }
        }
    }

    @ViewBuilder
    private var navigationControls: some View {
        if viewModel.canStartReview {
            HStack(spacing: 10) {
                if step != .cashFlow && completedReview == nil {
                    Button("monthlyReview.back") {
                        step = step.previous
                    }
                    .buttonStyle(.bordered)
                    .tint(DebtFlowColors.primaryPurple)
                }

                PrimaryButton(step == .summary ? "monthlyReview.complete" : "monthlyReview.next", iconName: step == .summary ? "checkmark.circle.fill" : "arrow.right") {
                    advance()
                }
            }
        }
    }

    private func choiceButton(_ title: LocalizedStringKey, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(selected ? .white : DebtFlowColors.primaryPurple)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(selected ? DebtFlowColors.primaryPurple : DebtFlowColors.softPurple.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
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
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 130)
        }
    }

    private func cashFlowBinding(_ keyPath: WritableKeyPath<CashFlow, Double>) -> Binding<Double> {
        Binding(
            get: { viewModel.cashFlow[keyPath: keyPath] },
            set: { value in
                var cashFlow = viewModel.cashFlow
                cashFlow[keyPath: keyPath] = max(0, value)
                viewModel.cashFlow = cashFlow
            }
        )
    }

    private func customPaymentBinding(for debt: Debt) -> Binding<Double> {
        Binding(
            get: {
                if case .custom(let amount) = viewModel.paymentChoices[debt.id] {
                    return amount
                }
                return 0
            },
            set: { value in
                viewModel.setPaymentChoice(.custom(max(0, value)), for: debt.id)
            }
        )
    }

    private func balanceBinding(for debt: Debt) -> Binding<Double> {
        Binding(
            get: { viewModel.balanceUpdates[debt.id] ?? debt.balance },
            set: { value in viewModel.setBalance(max(0, value), for: debt.id) }
        )
    }

    private func isChoice(_ choice: MonthlyReviewPaymentChoice, for debt: Debt) -> Bool {
        viewModel.paymentChoices[debt.id] == choice
    }

    private func choiceLabel(for debt: Debt) -> LocalizedStringKey {
        switch viewModel.paymentChoices[debt.id] {
        case .recommended:
            "monthlyReview.payment.recommended"
        case .minimum:
            "monthlyReview.payment.minimum"
        case .custom:
            "monthlyReview.payment.custom"
        case .notPaidYet:
            "monthlyReview.payment.notYet"
        case .alreadyRecorded:
            "monthlyReview.payment.already"
        case nil:
            "monthlyReview.payment.notYet"
        }
    }

    private func advance() {
        guard completedReview == nil else {
            dismiss()
            return
        }

        if step == .summary {
            complete()
        } else {
            step = step.next
        }
    }

    private func complete() {
        do {
            let result = try viewModel.complete()
            onComplete(result)
            completedReview = result.review
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }
}

private enum MonthlyReviewStep: CaseIterable {
    case cashFlow
    case payments
    case balances
    case summary

    var titleKey: LocalizedStringKey {
        switch self {
        case .cashFlow: "monthlyReview.step.cashFlow"
        case .payments: "monthlyReview.step.payments"
        case .balances: "monthlyReview.step.balances"
        case .summary: "monthlyReview.step.summary"
        }
    }

    var progress: Double {
        switch self {
        case .cashFlow: 0.25
        case .payments: 0.5
        case .balances: 0.75
        case .summary: 1
        }
    }

    var next: MonthlyReviewStep {
        switch self {
        case .cashFlow: .payments
        case .payments: .balances
        case .balances: .summary
        case .summary: .summary
        }
    }

    var previous: MonthlyReviewStep {
        switch self {
        case .cashFlow: .cashFlow
        case .payments: .cashFlow
        case .balances: .payments
        case .summary: .balances
        }
    }
}
