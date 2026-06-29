import SwiftUI

public struct AccountsView: View {
    @State private var viewModel: AccountsViewModel
    @State private var editor: DebtEditorState?
    @State private var debtPendingDeletion: Debt?
    @State private var errorMessage: String?
    private let currencyCode: String
    private let onChange: ([Debt]) -> Void

    public init(
        viewModel: AccountsViewModel = AccountsViewModel(),
        currencyCode: String = "USD",
        onChange: @escaping ([Debt]) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.currencyCode = currencyCode
        self.onChange = onChange
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                summary

                if viewModel.debts.isEmpty {
                    EmptyStateView(
                        iconName: "creditcard",
                        title: "accounts.empty.title",
                        message: "accounts.empty.message"
                    )
                } else {
                    activeSection
                    archivedSection
                }
            }
            .padding(20)
        }
        .debtFlowTabScrollPadding()
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("tab.accounts")
        .debtFlowNavigationTitleDisplayMode()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editor = .add
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(Text("accounts.add"))
            }
        }
        .sheet(item: $editor) { state in
            DebtFormView(state: state) { debt in
                do {
                    switch state.mode {
                    case .add:
                        try viewModel.addDebt(debt)
                    case .edit:
                        try viewModel.updateDebt(debt)
                    }
                    onChange(viewModel.debts)
                    editor = nil
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
        .confirmationDialog(
            Text("accounts.delete.confirm.title"),
            isPresented: Binding(
                get: { debtPendingDeletion != nil },
                set: { if !$0 { debtPendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("accounts.delete.confirm.action", role: .destructive) {
                guard let debt = debtPendingDeletion else { return }
                do {
                    try viewModel.permanentlyDeleteDebt(id: debt.id)
                    onChange(viewModel.debts)
                    debtPendingDeletion = nil
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
            Button("accounts.delete.confirm.cancel", role: .cancel) {
                debtPendingDeletion = nil
            }
        } message: {
            Text("accounts.delete.confirm.message")
        }
        .alert("accounts.error.title", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("accounts.error.dismiss", role: .cancel) {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var summary: some View {
        GradientSummaryCard(
            title: "accounts.summary.title",
            value: DebtFlowFormatters.currency(viewModel.totalBalance, currencyCode: currencyCode),
            subtitle: "accounts.summary.subtitle",
            progress: viewModel.debts.isEmpty ? 0 : viewModel.activeDebts.reduce(0) { $0 + viewModel.progress(for: $1) } / Double(max(viewModel.activeDebts.count, 1))
        )
    }

    private var activeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("accounts.active.title", subtitle: "accounts.active.subtitle")
            ForEach(viewModel.activeDebts) { debt in
                debtCard(for: debt)
            }
        }
    }

    @ViewBuilder
    private var archivedSection: some View {
        if !viewModel.archivedDebts.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("accounts.archived.title")
                ForEach(viewModel.archivedDebts) { debt in
                    debtCard(for: debt)
                        .opacity(0.72)
                }
            }
        }
    }

    private func debtCard(for debt: Debt) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            DebtCard(
                name: debt.name,
                type: debt.type.localizedKey,
                balance: DebtFlowFormatters.currency(debt.balance, currencyCode: currencyCode),
                apr: "\(debt.apr.formatted(.number.precision(.fractionLength(0...2))))%",
                aprLabel: "label.apr",
                minimumPayment: DebtFlowFormatters.currency(debt.minimumPayment, currencyCode: currencyCode),
                minimumPaymentLabel: "label.minimumPayment",
                dueDay: "\(debt.dueDay)",
                dueDayLabel: "label.dueDay",
                progress: viewModel.progress(for: debt),
                iconName: debt.type.iconName
            )

            HStack(spacing: 8) {
                accountAction("accounts.edit", iconName: "pencil") {
                    editor = .edit(debt)
                }

                if debt.isActive {
                    accountAction("accounts.archive", iconName: "archivebox") {
                        if (try? viewModel.archiveDebt(id: debt.id)) != nil {
                            onChange(viewModel.debts)
                        }
                    }
                    accountAction("accounts.paidOff", iconName: "checkmark.circle") {
                        if (try? viewModel.markPaidOff(id: debt.id)) != nil {
                            onChange(viewModel.debts)
                        }
                    }
                }

                Button(role: .destructive) {
                    debtPendingDeletion = debt
                } label: {
                    Image(systemName: "trash")
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(Text("accounts.delete"))
            }
        }
    }

    private func accountAction(_ title: LocalizedStringKey, iconName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: iconName)
                .frame(width: 36, height: 36)
        }
        .buttonStyle(.bordered)
        .tint(DebtFlowColors.primaryPurple)
        .accessibilityLabel(Text(title))
    }
}

public struct DebtFormView: View {
    @Environment(\.dismiss) private var dismiss
    private let state: DebtEditorState
    private let onSave: (Debt) -> Void

    @State private var name: String
    @State private var type: DebtType
    @State private var balance: Double
    @State private var originalBalance: Double
    @State private var apr: Double
    @State private var minimumPayment: Double
    @State private var dueDay: Int
    @State private var priority: Int

    public init(state: DebtEditorState, onSave: @escaping (Debt) -> Void) {
        self.state = state
        self.onSave = onSave
        let debt = state.debt
        self._name = State(initialValue: debt.name)
        self._type = State(initialValue: debt.type)
        self._balance = State(initialValue: debt.balance)
        self._originalBalance = State(initialValue: debt.originalBalance)
        self._apr = State(initialValue: debt.apr)
        self._minimumPayment = State(initialValue: debt.minimumPayment)
        self._dueDay = State(initialValue: debt.dueDay)
        self._priority = State(initialValue: debt.priority ?? 1)
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("accounts.form.section.details") {
                    TextField("accounts.form.name", text: $name)
                    Picker("accounts.form.type", selection: $type) {
                        ForEach(DebtType.allCases, id: \.self) { debtType in
                            Text(debtType.localizedKey).tag(debtType)
                        }
                    }
                }

                Section("accounts.form.section.numbers") {
                    TextField("accounts.form.balance", value: $balance, format: .number)
                    TextField("accounts.form.originalBalance", value: $originalBalance, format: .number)
                    TextField("accounts.form.apr", value: $apr, format: .number)
                    TextField("accounts.form.minimumPayment", value: $minimumPayment, format: .number)
                    Stepper(value: $dueDay, in: 1...31) {
                        FormRow(label: "accounts.form.dueDay", value: "\(dueDay)")
                    }
                    Stepper(value: $priority, in: 1...99) {
                        FormRow(label: "accounts.form.priority", value: "\(priority)")
                    }
                }
            }
            .navigationTitle(state.mode.titleKey)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("accounts.form.cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("accounts.form.save") {
                        onSave(makeDebt())
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func makeDebt() -> Debt {
        Debt(
            id: state.debt.id,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            type: type,
            balance: max(0, balance),
            originalBalance: max(balance, originalBalance),
            apr: max(0, apr),
            minimumPayment: max(0, minimumPayment),
            dueDay: dueDay,
            priority: priority,
            isActive: state.debt.isActive,
            createdAt: state.debt.createdAt,
            updatedAt: Date()
        )
    }
}

public struct DebtEditorState: Identifiable {
    public enum Mode {
        case add
        case edit

        var titleKey: LocalizedStringKey {
            switch self {
            case .add: "accounts.add"
            case .edit: "accounts.edit"
            }
        }
    }

    public var id: UUID
    public var mode: Mode
    public var debt: Debt

    public static var add: DebtEditorState {
        DebtEditorState(
            id: UUID(),
            mode: .add,
            debt: Debt(
                name: "",
                type: .creditCard,
                balance: 0,
                originalBalance: 0,
                apr: 0,
                minimumPayment: 0,
                dueDay: 1,
                priority: 1
            )
        )
    }

    public static func edit(_ debt: Debt) -> DebtEditorState {
        DebtEditorState(id: debt.id, mode: .edit, debt: debt)
    }
}

public extension DebtType {
    var localizedKey: LocalizedStringKey {
        switch self {
        case .creditCard: "debtType.creditCard"
        case .personalLoan: "debtType.personalLoan"
        case .studentLoan: "debtType.studentLoan"
        case .autoLoan: "debtType.autoLoan"
        case .friendLoan: "debtType.friendLoan"
        case .mortgage: "debtType.mortgage"
        case .other: "debtType.other"
        }
    }

    var iconName: String {
        switch self {
        case .creditCard: "creditcard.fill"
        case .personalLoan: "person.text.rectangle.fill"
        case .studentLoan: "graduationcap.fill"
        case .autoLoan: "car.fill"
        case .friendLoan: "person.2.fill"
        case .mortgage: "house.fill"
        case .other: "doc.text.fill"
        }
    }
}
