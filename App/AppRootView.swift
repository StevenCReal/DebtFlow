import SwiftUI

public struct AppRootView: View {
    @State private var showOnboarding: Bool

    public init(showOnboarding: Bool = true) {
        self.showOnboarding = showOnboarding
    }

    public var body: some View {
        Group {
            if showOnboarding {
                OnboardingView {
                    showOnboarding = false
                }
            } else {
                RootTabView()
            }
        }
    }
}
