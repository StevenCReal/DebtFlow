import SwiftUI

public struct ProfileView: View {
    @State private var viewModel: SettingsViewModel
    @State private var errorMessage: String?

    private let currencyCodes = ["USD", "HKD", "CNY", "EUR", "GBP"]

    public init(viewModel: SettingsViewModel = SettingsViewModel()) {
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                header
                localSummary
                planningPreferences
                notificationPreferences
                privacyNotice
            }
            .padding(20)
        }
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("tab.profile")
        .debtFlowNavigationTitleDisplayMode()
        .alert("profile.error.title", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("profile.error.dismiss", role: .cancel) {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("profile.title")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)

            Text("profile.subtitle")
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var localSummary: some View {
        GradientSummaryCard(
            title: "profile.local.title",
            value: "DebtFlow",
            subtitle: "profile.local.subtitle",
            progress: 1
        )
    }

    private var planningPreferences: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("profile.planning.title", subtitle: "profile.planning.subtitle")

            Picker("profile.strategy", selection: Binding<RepaymentStrategy>(
                get: { viewModel.preferences.selectedStrategy },
                set: { strategy in update { try viewModel.updateStrategy(strategy) } }
            )) {
                ForEach(RepaymentStrategy.allCases, id: \.self) { strategy in
                    Text(strategy.localizedKey).tag(strategy)
                }
            }
            .pickerStyle(.segmented)

            Picker("profile.currency", selection: Binding<String>(
                get: { viewModel.preferences.currencyCode },
                set: { currencyCode in update { try viewModel.updateCurrencyCode(currencyCode) } }
            )) {
                ForEach(currencyCodes, id: \.self) { code in
                    Text(code).tag(code)
                }
            }
            .pickerStyle(.menu)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var notificationPreferences: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("profile.notifications.title", subtitle: "profile.notifications.subtitle")

            settingToggle("profile.notifications.master", isOn: Binding<Bool>(
                get: { viewModel.preferences.notificationsEnabled },
                set: { isEnabled in update { try viewModel.setNotificationsEnabled(isEnabled) } }
            ))

            settingToggle("profile.notifications.dueDate", isOn: Binding<Bool>(
                get: { viewModel.preferences.dueDateReminderEnabled },
                set: { isEnabled in update { try viewModel.setDueDateReminderEnabled(isEnabled) } }
            ))

            settingToggle("profile.notifications.payment", isOn: Binding<Bool>(
                get: { viewModel.preferences.paymentReminderEnabled },
                set: { isEnabled in update { try viewModel.setPaymentReminderEnabled(isEnabled) } }
            ))

            settingToggle("profile.notifications.review", isOn: Binding<Bool>(
                get: { viewModel.preferences.monthlyReviewReminderEnabled },
                set: { isEnabled in update { try viewModel.setMonthlyReviewReminderEnabled(isEnabled) } }
            ))
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private var privacyNotice: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .foregroundStyle(DebtFlowColors.mint)
                .frame(width: 36, height: 36)
                .background(DebtFlowColors.mint.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text("profile.privacy.title")
                    .font(.headline)
                    .foregroundStyle(DebtFlowColors.deepNavy)
                Text("profile.privacy.message")
                    .font(.subheadline)
                    .foregroundStyle(DebtFlowColors.mutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.mint.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func settingToggle(_ title: LocalizedStringKey, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DebtFlowColors.deepNavy)
        }
        .tint(DebtFlowColors.primaryPurple)
    }

    private func update(_ action: () throws -> Void) {
        do {
            try action()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
