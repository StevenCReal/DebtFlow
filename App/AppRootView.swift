import SwiftUI

public struct AppRootView: View {
    @State private var showOnboarding: Bool
    private let showOnboardingOverride: Bool?
    private let userPreferencesStore: UserPreferencesStoring

    public init(
        showOnboarding: Bool? = nil,
        userPreferencesStore: UserPreferencesStoring = LocalPersistenceContainer.appContainer().userPreferencesStore
    ) {
        self.showOnboardingOverride = showOnboarding
        self._showOnboarding = State(initialValue: showOnboarding ?? true)
        self.userPreferencesStore = userPreferencesStore
    }

    public var body: some View {
        Group {
            if showOnboarding {
                OnboardingView {
                    persistOnboardingCompletion()
                    showOnboarding = false
                }
            } else {
                RootTabView()
            }
        }
        .task {
            loadOnboardingState()
        }
    }
}

private extension AppRootView {
    func loadOnboardingState() {
        guard showOnboardingOverride == nil else { return }

        do {
            let preferences = try userPreferencesStore.loadUserPreferences() ?? .defaultDebtFlowPreferences
            showOnboarding = !preferences.hasCompletedOnboarding
        } catch {
            showOnboarding = true
        }
    }

    func persistOnboardingCompletion() {
        do {
            var preferences = try userPreferencesStore.loadUserPreferences() ?? .defaultDebtFlowPreferences
            preferences.hasCompletedOnboarding = true
            try userPreferencesStore.saveUserPreferences(preferences)
        } catch {
            var preferences = UserPreferences.defaultDebtFlowPreferences
            preferences.hasCompletedOnboarding = true
            try? userPreferencesStore.saveUserPreferences(preferences)
        }
    }
}
