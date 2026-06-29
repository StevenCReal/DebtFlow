import SwiftUI

public struct MilestonesView: View {
    private let viewModel: MilestonesViewModel

    public init(viewModel: MilestonesViewModel = MilestonesViewModel()) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DebtFlowSpacing.sectionSpacing) {
                header
                summary
                metrics
                currentMilestone
                timeline
            }
            .padding(20)
        }
        .debtFlowTabScrollPadding()
        .background(DebtFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("tab.milestones")
        .debtFlowNavigationTitleDisplayMode()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("milestones.title")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)

            Text("milestones.subtitle")
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var summary: some View {
        GradientSummaryCard(
            title: "milestones.summary.title",
            value: "\(viewModel.completedCount)/\(viewModel.totalCount)",
            subtitle: "milestones.summary.subtitle",
            progress: viewModel.completionProgress
        )
    }

    private var metrics: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                iconName: "checkmark.seal.fill",
                title: "milestones.completed",
                value: "\(viewModel.completedCount)",
                tint: DebtFlowColors.mint
            )
            MetricCard(
                iconName: "lock.fill",
                title: "milestones.locked",
                value: "\(viewModel.lockedCount)",
                tint: DebtFlowColors.coral
            )
        }
    }

    @ViewBuilder
    private var currentMilestone: some View {
        if let milestone = viewModel.currentMilestone {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("milestones.current.title", subtitle: "milestones.current.subtitle")
                milestoneFocusCard(milestone, iconName: "sparkles", tint: DebtFlowColors.primaryPurple)
            }
        }
    }

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader("milestones.timeline.title", subtitle: "milestones.timeline.subtitle")
            MilestoneTimelineView(milestones: viewModel.milestones)

            if let next = viewModel.nextLockedMilestone {
                milestoneFocusCard(next, iconName: "flag.checkered", tint: DebtFlowColors.coral)
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }

    private func milestoneFocusCard(_ milestone: Milestone, iconName: String, tint: Color) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: iconName)
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(milestone.title))
                    .font(.headline)
                    .foregroundStyle(DebtFlowColors.deepNavy)
                if !milestone.subtitle.isEmpty {
                    Text(LocalizedStringKey(milestone.subtitle))
                        .font(.subheadline)
                        .foregroundStyle(DebtFlowColors.mutedText)
                }
                Text(LocalizedStringKey(milestone.dateText))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.mutedText)
            }

            Spacer(minLength: 0)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(tint.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }
}
