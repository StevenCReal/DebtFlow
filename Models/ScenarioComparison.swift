import Foundation

public enum ScenarioComparisonKind: String, Codable, CaseIterable, Sendable {
    case current
    case conservative
    case aggressive
    case custom
}

public struct ScenarioComparisonResult: Identifiable, Equatable, Sendable {
    public var id: ScenarioComparisonKind { kind }
    public var kind: ScenarioComparisonKind
    public var plan: RepaymentPlan
    public var extraMonthlyPaymentAdjustment: Double
    public var emergencyReserveContribution: Double

    public init(
        kind: ScenarioComparisonKind,
        plan: RepaymentPlan,
        extraMonthlyPaymentAdjustment: Double,
        emergencyReserveContribution: Double
    ) {
        self.kind = kind
        self.plan = plan
        self.extraMonthlyPaymentAdjustment = extraMonthlyPaymentAdjustment
        self.emergencyReserveContribution = emergencyReserveContribution
    }
}
