import SwiftUI

public enum DebtFlowColors {
    public static let primaryPurple = Color(red: 0.42, green: 0.25, blue: 0.84)
    public static let softPurple = Color(red: 0.78, green: 0.69, blue: 0.96)
    public static let coral = Color(red: 0.96, green: 0.42, blue: 0.36)
    public static let mint = Color(red: 0.22, green: 0.72, blue: 0.52)
    public static let deepNavy = Color(red: 0.07, green: 0.10, blue: 0.22)
    public static let cardBackground = Color(red: 1.00, green: 0.99, blue: 0.96)
    public static let appBackground = Color(red: 0.98, green: 0.96, blue: 0.91)
    public static let mutedText = Color(red: 0.42, green: 0.44, blue: 0.52)

    public static let brandGradient = LinearGradient(
        colors: [primaryPurple, softPurple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

public enum DebtFlowSpacing {
    public static let cardRadius: CGFloat = 8
    public static let cardPadding: CGFloat = 16
    public static let sectionSpacing: CGFloat = 20
    public static let tabBarScrollBottomPadding: CGFloat = 180
}

public extension View {
    func debtFlowTabScrollPadding() -> some View {
        safeAreaPadding(.bottom, DebtFlowSpacing.tabBarScrollBottomPadding)
    }
}

public struct GradientSummaryCard: View {
    private let title: LocalizedStringKey
    private let value: String
    private let subtitle: LocalizedStringKey
    private let progress: Double

    public init(title: LocalizedStringKey, value: String, subtitle: LocalizedStringKey, progress: Double) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.progress = progress
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.86))

            Text(value)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.72)

            ProgressBarView(progress: progress, tint: .white, track: .white.opacity(0.22))

            Text(subtitle)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.88))
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.brandGradient)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        .shadow(color: DebtFlowColors.primaryPurple.opacity(0.20), radius: 14, x: 0, y: 8)
    }
}

public struct MetricCard: View {
    private let iconName: String
    private let title: LocalizedStringKey
    private let value: String
    private let tint: Color

    public init(iconName: String, title: LocalizedStringKey, value: String, tint: Color = DebtFlowColors.primaryPurple) {
        self.iconName = iconName
        self.title = title
        self.value = value
        self.tint = tint
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: iconName)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.12), in: Circle())

            Text(value)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(title)
                .font(.caption)
                .foregroundStyle(DebtFlowColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }
}

public struct RecommendationCard: View {
    private let title: LocalizedStringKey
    private let amount: String
    private let detail: LocalizedStringKey
    private let iconName: String
    private let tint: Color

    public init(title: LocalizedStringKey, amount: String, detail: LocalizedStringKey, iconName: String, tint: Color = DebtFlowColors.primaryPurple) {
        self.title = title
        self.amount = amount
        self.detail = detail
        self.iconName = iconName
        self.tint = tint
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: iconName)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DebtFlowColors.deepNavy)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(DebtFlowColors.mutedText)
            }

            Spacer(minLength: 12)

            Text(amount)
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(DebtFlowColors.deepNavy)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }
}

public struct MilestoneTimelineView: View {
    private let milestones: [Milestone]

    public init(milestones: [Milestone]) {
        self.milestones = milestones
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(milestones.enumerated()), id: \.element.id) { index, milestone in
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 0) {
                        Image(systemName: symbolName(for: milestone.status))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(color(for: milestone.status), in: Circle())

                        if index < milestones.count - 1 {
                            Rectangle()
                                .fill(DebtFlowColors.softPurple.opacity(0.45))
                                .frame(width: 2, height: 42)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizedStringKey(milestone.title))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(DebtFlowColors.deepNavy)
                        if !milestone.subtitle.isEmpty {
                            Text(LocalizedStringKey(milestone.subtitle))
                                .font(.caption)
                                .foregroundStyle(DebtFlowColors.mutedText)
                        }
                        Text(LocalizedStringKey(milestone.dateText))
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(DebtFlowColors.mutedText)
                    }
                    .padding(.bottom, 18)
                }
            }
        }
    }

    private func symbolName(for status: MilestoneStatus) -> String {
        switch status {
        case .completed: "checkmark"
        case .current: "sparkles"
        case .locked: "lock.fill"
        }
    }

    private func color(for status: MilestoneStatus) -> Color {
        switch status {
        case .completed: DebtFlowColors.mint
        case .current: DebtFlowColors.primaryPurple
        case .locked: DebtFlowColors.mutedText.opacity(0.45)
        }
    }
}

public struct ProgressBarView: View {
    public let progress: Double
    private let tint: Color
    private let track: Color

    public var clampedProgress: Double {
        min(1, max(0, progress))
    }

    public init(progress: Double, tint: Color = DebtFlowColors.mint, track: Color = DebtFlowColors.softPurple.opacity(0.24)) {
        self.progress = progress
        self.tint = tint
        self.track = track
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule()
                    .fill(tint)
                    .frame(width: proxy.size.width * clampedProgress)
            }
        }
        .frame(height: 8)
        .accessibilityValue(Text("\(Int(clampedProgress * 100))%"))
    }
}

public struct DebtCard: View {
    private let name: String
    private let type: LocalizedStringKey
    private let balance: String
    private let apr: String
    private let aprLabel: LocalizedStringKey
    private let minimumPayment: String
    private let minimumPaymentLabel: LocalizedStringKey
    private let dueDay: String
    private let dueDayLabel: LocalizedStringKey
    private let progress: Double
    private let iconName: String

    public init(
        name: String,
        type: LocalizedStringKey,
        balance: String,
        apr: String,
        aprLabel: LocalizedStringKey,
        minimumPayment: String,
        minimumPaymentLabel: LocalizedStringKey,
        dueDay: String,
        dueDayLabel: LocalizedStringKey,
        progress: Double,
        iconName: String = "creditcard.fill"
    ) {
        self.name = name
        self.type = type
        self.balance = balance
        self.apr = apr
        self.aprLabel = aprLabel
        self.minimumPayment = minimumPayment
        self.minimumPaymentLabel = minimumPaymentLabel
        self.dueDay = dueDay
        self.dueDayLabel = dueDayLabel
        self.progress = progress
        self.iconName = iconName
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundStyle(DebtFlowColors.primaryPurple)
                    .frame(width: 36, height: 36)
                    .background(DebtFlowColors.softPurple.opacity(0.24), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(name)
                        .font(.headline)
                        .foregroundStyle(DebtFlowColors.deepNavy)
                    Text(type)
                        .font(.caption)
                        .foregroundStyle(DebtFlowColors.mutedText)
                }

                Spacer()

                AmountText(balance, style: .headline)
            }

            ProgressBarView(progress: progress)

            HStack {
                FormRow(label: aprLabel, value: apr)
                FormRow(label: minimumPaymentLabel, value: minimumPayment)
                FormRow(label: dueDayLabel, value: dueDay)
            }
        }
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }
}

public struct SectionHeader: View {
    private let title: LocalizedStringKey
    private let subtitle: LocalizedStringKey?

    public init(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundStyle(DebtFlowColors.deepNavy)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(DebtFlowColors.mutedText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

public struct EmptyStateView: View {
    private let iconName: String
    private let title: LocalizedStringKey
    private let message: LocalizedStringKey

    public init(iconName: String, title: LocalizedStringKey, message: LocalizedStringKey) {
        self.iconName = iconName
        self.title = title
        self.message = message
    }

    public var body: some View {
        VStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundStyle(DebtFlowColors.primaryPurple)
                .frame(width: 44, height: 44)
                .background(DebtFlowColors.softPurple.opacity(0.20), in: Circle())
            Text(title)
                .font(.headline)
                .foregroundStyle(DebtFlowColors.deepNavy)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(DebtFlowColors.mutedText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(DebtFlowSpacing.cardPadding)
        .background(DebtFlowColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
    }
}

public struct PrimaryButton: View {
    private let title: LocalizedStringKey
    private let iconName: String?
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, iconName: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.iconName = iconName
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let iconName {
                    Image(systemName: iconName)
                }
                Text(title)
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(DebtFlowColors.primaryPurple)
            .clipShape(RoundedRectangle(cornerRadius: DebtFlowSpacing.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

public struct FormRow: View {
    private let label: LocalizedStringKey
    private let value: String

    public init(label: LocalizedStringKey, value: String) {
        self.label = label
        self.value = value
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(DebtFlowColors.mutedText)
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(DebtFlowColors.deepNavy)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

public struct AmountText: View {
    public enum Style {
        case headline
        case metric
        case compact
    }

    private let text: String
    private let style: Style

    public init(_ text: String, style: Style = .metric) {
        self.text = text
        self.style = style
    }

    public var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(DebtFlowColors.deepNavy)
            .lineLimit(1)
            .minimumScaleFactor(0.70)
            .monospacedDigit()
    }

    private var font: Font {
        switch style {
        case .headline:
            .system(.headline, design: .rounded, weight: .bold)
        case .metric:
            .system(.title2, design: .rounded, weight: .bold)
        case .compact:
            .system(.subheadline, design: .rounded, weight: .semibold)
        }
    }
}
