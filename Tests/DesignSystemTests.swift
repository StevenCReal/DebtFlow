import SwiftUI
import Testing
@testable import DebtFlow

@MainActor
@Suite("DebtFlow design system")
struct DesignSystemTests {
    @Test
    func progressBarClampsProgress() {
        #expect(ProgressBarView(progress: -0.4).clampedProgress == 0)
        #expect(ProgressBarView(progress: 0.42).clampedProgress == 0.42)
        #expect(ProgressBarView(progress: 1.8).clampedProgress == 1)
    }

    @Test
    func coreComponentsCanBeInstantiated() {
        _ = GradientSummaryCard(title: "total_debt", value: "$68,450", subtitle: "paid_off", progress: 0.32)
        _ = MetricCard(iconName: "calendar", title: "months_remaining", value: "18")
        _ = RecommendationCard(title: "pay_down", amount: "$4,500", detail: "high_interest", iconName: "arrow.down.circle.fill")
        _ = MilestoneTimelineView(milestones: SampleData.milestones)
        _ = DebtCard(
            name: "Chase Card",
            type: "credit_card",
            balance: "$18,450",
            apr: "19.24%",
            aprLabel: "apr",
            minimumPayment: "$450",
            minimumPaymentLabel: "minimum_payment",
            dueDay: "20",
            dueDayLabel: "due_day",
            progress: 0.32
        )
        _ = SectionHeader("section_title", subtitle: "section_subtitle")
        _ = EmptyStateView(iconName: "tray", title: "empty_title", message: "empty_message")
        _ = PrimaryButton("continue", iconName: "arrow.right") {}
        _ = FormRow(label: "label", value: "value")
        _ = AmountText("$1,000")

        #expect(DebtFlowSpacing.cardRadius == 8)
    }
}
