import SwiftUI

public struct QuickPaymentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PaymentRecordingViewModel
    @State private var customAmounts: [UUID: Double]
    @State private var errorMessage: String?

    private let recommendations: [PaymentRecommendation]
    private let currencyCode: String
    private let onSave: ([Debt], [Payment]) -> Void

    public init(
        viewModel: PaymentRecordingViewModel,
        recommendations: [PaymentRecommendation],
        currencyCode: String = "USD",
        onSave: @escaping ([Debt], [Payment]) -> Void = { _, _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self._customAmounts = State(initialValue: Dictionary(uniqueKeysWithValues: recommendations.map { ($0.debtId, $0.recommendedPayment) }))
        self.recommendations = recommendations
        self.currencyCode = currencyCode
        self.onSave = onSave
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    SectionHeader("quickPayment.title", subtitle: "quickPayment.subtitle")

                    if viewModel.activeDebts.isEmpty {
                        EmptyStateView(iconName: "checkmark.seal.fill", title: "quickPayment.empty.title", message: "quickPayment.empty.message")
                    } else {
                        ForEach(viewModel.activeDebts) { debt in
                            quickCard(for: debt)
                        }
                    }
                }
                .padding(20)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle("quickPayment.navTitle")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("payment.cancel") {
                        dismiss()
                    }
                }
            }
            .alert("payment.error.title", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("payment.error.dismiss", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func quickCard(for debt: Debt) -> some View {
        let recommendation = recommendations.first { $0.debtId == debt.id }
        let status = PaymentStatusService.summary(for: debt, payments: viewModel.payments).status

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(debt.name)
                        .font(.headline)
                        .foregroundStyle(DebtFlowColors.deepNavy)
                    Text(String.localizedStringWithFormat(
                        String(localized: "quickPayment.minimum"),
                        currency(debt.minimumPayment)
                    ))
                    .font(.caption)
                    .foregroundStyle(DebtFlowColors.mutedText)
                }
                Spacer()
                PaymentStatusBadge(status: status)
            }

            HStack(spacing: 8) {
                quickAction("quickPayment.payMinimum", iconName: "checkmark.circle") {
                    record(debtID: debt.id, amount: debt.minimumPayment, type: .minimum)
                }
                quickAction("quickPayment.payRecommended", iconName: "arrow.down.circle") {
                    record(debtID: debt.id, amount: recommendation?.recommendedPayment ?? debt.minimumPayment, type: .extra)
                }
            }

            HStack(spacing: 10) {
                TextField("quickPayment.customAmount", value: customAmountBinding(for: debt), format: .number)
                    .debtFlowDecimalKeyboard()
                    .textFieldStyle(.roundedBorder)
                Button("quickPayment.payCustom") {
                    record(debtID: debt.id, amount: customAmounts[debt.id] ?? 0, type: .custom)
                }
                .buttonStyle(.bordered)
                .tint(DebtFlowColors.primaryPurple)
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func quickAction(_ title: LocalizedStringKey, iconName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: iconName)
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(DebtFlowColors.primaryPurple)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(DebtFlowColors.softPurple.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func customAmountBinding(for debt: Debt) -> Binding<Double> {
        Binding(
            get: { customAmounts[debt.id] ?? 0 },
            set: { customAmounts[debt.id] = max(0, $0) }
        )
    }

    private func record(debtID: UUID, amount: Double, type: PaymentType) {
        do {
            try viewModel.recordPayment(debtID: debtID, amount: amount, paymentType: type)
            onSave(viewModel.debts, viewModel.payments)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }
}
