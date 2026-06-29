import SwiftUI

public struct ProfileView: View {
    @State private var viewModel: SettingsViewModel
    @State private var errorMessage: String?
    @State private var infoSheet: ProfileInfoSheet?
    @State private var debtExportURL: URL?
    @State private var paymentExportURL: URL?
    @State private var backupExportURL: URL?

    private let currencyCodes = ["USD", "HKD", "CNY", "EUR", "GBP"]
    private let debts: [Debt]
    private let cashFlow: CashFlow
    private let payments: [Payment]
    private let monthlyReviews: [MonthlyReview]
    private let notificationPlanner: LocalNotificationPlanning
    private let notificationScheduler: LocalNotificationScheduling?
    private let onPreferencesChanged: (UserPreferences) -> Void

    public init(
        viewModel: SettingsViewModel = SettingsViewModel(),
        debts: [Debt] = SampleData.debts,
        cashFlow: CashFlow = SampleData.cashFlow,
        payments: [Payment] = [],
        monthlyReviews: [MonthlyReview] = [],
        notificationPlanner: LocalNotificationPlanning = LocalNotificationPlanner(),
        notificationScheduler: LocalNotificationScheduling? = nil,
        onPreferencesChanged: @escaping (UserPreferences) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.debts = debts
        self.cashFlow = cashFlow
        self.payments = payments
        self.monthlyReviews = monthlyReviews
        self.notificationPlanner = notificationPlanner
        self.notificationScheduler = notificationScheduler
        self.onPreferencesChanged = onPreferencesChanged
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                header
                localSummary
                planningPreferences
                notificationPreferences
                exportSection
                privacyNotice
                legalLinks
            }
            .padding(20)
        }
        .debtFlowTabScrollPadding()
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
        .sheet(item: $infoSheet) { sheet in
            ProfileInfoDetailView(sheet: sheet)
        }
        .task(id: exportRefreshID) {
            prepareExportFiles()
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

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("profile.export.title", subtitle: "profile.export.subtitle")

            if let debtExportURL {
                ShareLink(item: debtExportURL) {
                    exportButtonLabel("profile.export.debts", iconName: "creditcard.fill")
                }
                .buttonStyle(.plain)
            }

            if let paymentExportURL {
                ShareLink(item: paymentExportURL) {
                    exportButtonLabel("profile.export.payments", iconName: "doc.text.fill")
                }
                .buttonStyle(.plain)
            }

            if let backupExportURL {
                ShareLink(item: backupExportURL) {
                    exportButtonLabel("profile.export.backup", iconName: "externaldrive.fill")
                }
                .buttonStyle(.plain)
            }

            Text("profile.export.backupWarning")
                .font(.footnote)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func exportButtonLabel(_ title: LocalizedStringKey, iconName: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .foregroundStyle(DebtFlowColors.primaryPurple)
                .frame(width: 30, height: 30)
                .background(DebtFlowColors.softPurple.opacity(0.18), in: Circle())
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DebtFlowColors.deepNavy)
            Spacer()
            Image(systemName: "square.and.arrow.up")
                .font(.caption.weight(.bold))
                .foregroundStyle(DebtFlowColors.mutedText)
        }
        .contentShape(Rectangle())
    }

    private var legalLinks: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("profile.legal.title", subtitle: "profile.legal.subtitle")

            profileLinkButton("profile.legal.privacy", iconName: "lock.doc.fill") {
                infoSheet = .privacy
            }

            profileLinkButton("profile.legal.disclaimer", iconName: "exclamationmark.shield.fill") {
                infoSheet = .disclaimer
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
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
            let preferences = viewModel.preferences
            onPreferencesChanged(preferences)
            scheduleNotifications(for: preferences)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func scheduleNotifications(for preferences: UserPreferences) {
        guard let notificationScheduler else { return }

        let requests = notificationPlanner.makeRequests(preferences: preferences, debts: debts)
        Task {
            do {
                try await notificationScheduler.replaceScheduledNotifications(with: requests)
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private var exportRefreshID: String {
        "\(debts.map(\.updatedAt).map(\.timeIntervalSince1970))-\(payments.map(\.id))-\(monthlyReviews.map(\.id))-\(cashFlow.updatedAt.timeIntervalSince1970)-\(viewModel.preferences.updatedExportKey)"
    }

    private func prepareExportFiles() {
        do {
            debtExportURL = try CSVExportFileWriter.writeDebtExport(debts)
            paymentExportURL = try CSVExportFileWriter.writePaymentExport(payments, debts: debts)
            backupExportURL = try BackupExportFileWriter.writeBackup(
                debts: debts,
                cashFlow: cashFlow,
                payments: payments,
                preferences: viewModel.preferences,
                monthlyReviews: monthlyReviews
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func profileLinkButton(_ title: LocalizedStringKey, iconName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundStyle(DebtFlowColors.primaryPurple)
                    .frame(width: 30, height: 30)
                    .background(DebtFlowColors.softPurple.opacity(0.18), in: Circle())
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.deepNavy)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DebtFlowColors.mutedText)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private extension UserPreferences {
    var updatedExportKey: String {
        "\(currencyCode)-\(selectedStrategy.rawValue)-\(notificationsEnabled)-\(dueDateReminderEnabled)-\(monthlyReviewReminderEnabled)-\(paymentReminderEnabled)-\(languageCode ?? "")-\(hasCompletedOnboarding)"
    }
}

public enum ProfileInfoSheet: String, Identifiable {
    case privacy
    case disclaimer

    public var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .privacy: "profile.privacyDetail.title"
        case .disclaimer: "profile.disclaimer.title"
        }
    }

    var iconName: String {
        switch self {
        case .privacy: "lock.shield.fill"
        case .disclaimer: "exclamationmark.triangle.fill"
        }
    }

    var messageKeys: [LocalizedStringKey] {
        switch self {
        case .privacy:
            ["profile.privacyDetail.item1", "profile.privacyDetail.item2", "profile.privacyDetail.item3"]
        case .disclaimer:
            ["profile.disclaimer.item1", "profile.disclaimer.item2", "profile.disclaimer.item3"]
        }
    }
}

public struct ProfileInfoDetailView: View {
    @Environment(\.dismiss) private var dismiss
    private let sheet: ProfileInfoSheet

    public init(sheet: ProfileInfoSheet) {
        self.sheet = sheet
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                    Image(systemName: sheet.iconName)
                        .font(.title2)
                        .foregroundStyle(DebtFlowColors.primaryPurple)
                        .frame(width: 48, height: 48)
                        .background(DebtFlowColors.softPurple.opacity(0.18), in: Circle())

                    ForEach(Array(sheet.messageKeys.enumerated()), id: \.offset) { _, key in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(DebtFlowColors.mint)
                            Text(key)
                                .font(.body)
                                .foregroundStyle(DebtFlowColors.deepNavy)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(20)
            }
            .background(DebtFlowColors.appBackground.ignoresSafeArea())
            .navigationTitle(sheet.titleKey)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("profile.legal.done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
