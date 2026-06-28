import SwiftUI

public struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    private let onComplete: () -> Void

    public init(viewModel: OnboardingViewModel = OnboardingViewModel(), onComplete: @escaping () -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onComplete = onComplete
    }

    public var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 28)

            VStack(spacing: 24) {
                icon

                VStack(spacing: 10) {
                    Text("onboarding.headline")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(DebtFlowColors.deepNavy)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.75)

                    Text("onboarding.subtitle")
                        .font(.subheadline)
                        .foregroundStyle(DebtFlowColors.mutedText)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 12) {
                    Text(LocalizedStringKey(viewModel.currentStepContent.titleKey))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(DebtFlowColors.deepNavy)
                        .multilineTextAlignment(.center)

                    Text(LocalizedStringKey(viewModel.currentStepContent.messageKey))
                        .font(.body)
                        .foregroundStyle(DebtFlowColors.mutedText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DebtFlowSpacing.cardPadding)
                .background(DebtFlowColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
            }
            .padding(.horizontal, 24)

            Spacer(minLength: 24)

            VStack(spacing: 16) {
                stepIndicators

                HStack(spacing: 12) {
                    if viewModel.canGoBack {
                        Button {
                            viewModel.goBack()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundStyle(DebtFlowColors.primaryPurple)
                                .frame(width: 48, height: 48)
                                .background(DebtFlowColors.softPurple.opacity(0.20))
                                .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("onboarding.back"))
                    }

                    PrimaryButton(viewModel.isLastStep ? "onboarding.finish" : "onboarding.next", iconName: "arrow.right") {
                        viewModel.advance()
                        if viewModel.isComplete {
                            onComplete()
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
    }

    private var icon: some View {
        Image(systemName: viewModel.currentStepContent.iconName)
            .font(.system(size: 42, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 92, height: 92)
            .background(accentColor, in: RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
            .shadow(color: accentColor.opacity(0.24), radius: 16, x: 0, y: 10)
            .accessibilityHidden(true)
    }

    private var stepIndicators: some View {
        HStack(spacing: 8) {
            ForEach(0..<viewModel.totalSteps, id: \.self) { index in
                Capsule()
                    .fill(index == viewModel.currentStep ? accentColor : DebtFlowColors.softPurple.opacity(0.35))
                    .frame(width: index == viewModel.currentStep ? 28 : 8, height: 8)
            }
        }
        .accessibilityLabel(Text("onboarding.progress"))
    }

    private var accentColor: Color {
        switch viewModel.currentStepContent.accent {
        case .purple: DebtFlowColors.primaryPurple
        case .coral: DebtFlowColors.coral
        case .mint: DebtFlowColors.mint
        }
    }
}
