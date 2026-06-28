import SwiftUI

public struct PaymentEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PaymentRecordingViewModel
    @State private var selectedDebtID: UUID?
    @State private var amount: Double
    @State private var date: Date
    @State private var note: String
    @State private var paymentType: PaymentType
    @State private var errorMessage: String?

    private let currencyCode: String
    private let onSave: ([Debt], [Payment]) -> Void

    public init(
        viewModel: PaymentRecordingViewModel = PaymentRecordingViewModel(),
        currencyCode: String = "USD",
        onSave: @escaping ([Debt], [Payment]) -> Void = { _, _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self._selectedDebtID = State(initialValue: viewModel.activeDebts.first?.id)
        self._amount = State(initialValue: viewModel.activeDebts.first?.minimumPayment ?? 0)
        self._date = State(initialValue: Date())
        self._note = State(initialValue: "")
        self._paymentType = State(initialValue: .custom)
        self.currencyCode = currencyCode
        self.onSave = onSave
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    summary
                    formCard
                    recentPayments
                }
                .padding(20)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle("payment.title")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("payment.cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("payment.save") {
                        save()
                    }
                    .disabled(selectedDebtID == nil || amount <= 0)
                }
            }
            .alert("payment.error.title", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("payment.error.dismiss", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
            .onChange(of: selectedDebtID) { _, _ in
                amount = selectedDebt?.minimumPayment ?? amount
            }
        }
    }

    private var summary: some View {
        GradientSummaryCard(
            title: "payment.summary.title",
            value: currency(amount),
            subtitle: "payment.summary.subtitle",
            progress: selectedDebtProgress
        )
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("payment.form.title", subtitle: "payment.form.subtitle")

            Picker("payment.debt", selection: $selectedDebtID) {
                ForEach(viewModel.activeDebts) { debt in
                    Text(debt.name).tag(Optional(debt.id))
                }
            }
            .pickerStyle(.menu)

            numericField("payment.amount", value: $amount, iconName: "banknote.fill", tint: DebtFlowColors.mint)

            Picker("payment.type", selection: $paymentType) {
                ForEach(PaymentType.allCases, id: \.self) { type in
                    Text(type.localizedKey).tag(type)
                }
            }
            .pickerStyle(.segmented)

            DatePicker("payment.date", selection: $date, displayedComponents: .date)

            TextField("payment.note", text: $note, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    @ViewBuilder
    private var recentPayments: some View {
        if !viewModel.payments.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("payment.recent.title")
                ForEach(viewModel.payments.prefix(3)) { payment in
                    paymentRow(payment)
                }
            }
            .padding(DebtFlowSpacing.cardPadding)
            .background(DebtFlowColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        }
    }

    private func paymentRow(_ payment: Payment) -> some View {
        HStack(spacing: 10) {
            Image(systemName: payment.paymentType.iconName)
                .foregroundStyle(DebtFlowColors.mint)
                .frame(width: 28, height: 28)
                .background(DebtFlowColors.mint.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(debtName(for: payment.debtId))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.deepNavy)
                Text(payment.paymentType.localizedKey)
                    .font(.caption)
                    .foregroundStyle(DebtFlowColors.mutedText)
            }

            Spacer()

            Text(currency(payment.amount))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DebtFlowColors.deepNavy)
        }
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

    private var selectedDebt: Debt? {
        guard let selectedDebtID else { return nil }
        return viewModel.debts.first { $0.id == selectedDebtID }
    }

    private var selectedDebtProgress: Double {
        guard let selectedDebt, selectedDebt.originalBalance > 0 else { return 0 }
        let projectedBalance = max(0, selectedDebt.balance - amount)
        return min(1, max(0, (selectedDebt.originalBalance - projectedBalance) / selectedDebt.originalBalance))
    }

    private func save() {
        guard let selectedDebtID else { return }
        do {
            try viewModel.recordPayment(
                debtID: selectedDebtID,
                amount: amount,
                date: date,
                note: note,
                paymentType: paymentType
            )
            onSave(viewModel.debts, viewModel.payments)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func debtName(for debtID: UUID) -> String {
        viewModel.debts.first { $0.id == debtID }?.name ?? String(localized: "payment.unknownDebt")
    }

    private func currency(_ amount: Double) -> String {
        DebtFlowFormatters.currency(amount, currencyCode: currencyCode)
    }
}

public extension PaymentType {
    var localizedKey: LocalizedStringKey {
        switch self {
        case .minimum: "payment.type.minimum"
        case .extra: "payment.type.extra"
        case .custom: "payment.type.custom"
        }
    }

    var iconName: String {
        switch self {
        case .minimum: "checkmark.circle.fill"
        case .extra: "arrow.up.circle.fill"
        case .custom: "plus.circle.fill"
        }
    }
}
