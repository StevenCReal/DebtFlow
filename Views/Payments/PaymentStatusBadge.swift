import SwiftUI

public struct PaymentStatusBadge: View {
    private let status: DebtPaymentStatus

    public init(status: DebtPaymentStatus) {
        self.status = status
    }

    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: status.iconName)
            Text(status.localizedKey)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(status.tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(status.tint.opacity(0.12))
        .clipShape(Capsule())
    }
}

public extension DebtPaymentStatus {
    var localizedKey: LocalizedStringKey {
        switch self {
        case .notDueYet: "payment.status.notDueYet"
        case .dueSoon: "payment.status.dueSoon"
        case .minimumPaid: "payment.status.minimumPaid"
        case .extraPaid: "payment.status.extraPaid"
        case .partiallyRecorded: "payment.status.partiallyRecorded"
        case .notRecorded: "payment.status.notRecorded"
        }
    }

    var iconName: String {
        switch self {
        case .notDueYet: "calendar"
        case .dueSoon: "clock.fill"
        case .minimumPaid: "checkmark.circle.fill"
        case .extraPaid: "arrow.up.circle.fill"
        case .partiallyRecorded: "circle.lefthalf.filled"
        case .notRecorded: "exclamationmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .notDueYet: DebtFlowColors.mutedText
        case .dueSoon: DebtFlowColors.coral
        case .minimumPaid, .extraPaid: DebtFlowColors.mint
        case .partiallyRecorded: DebtFlowColors.primaryPurple
        case .notRecorded: DebtFlowColors.coral
        }
    }
}
