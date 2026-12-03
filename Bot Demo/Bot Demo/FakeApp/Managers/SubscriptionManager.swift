import Foundation

@Observable
final class SubscriptionManager {
    private(set) var currentPlan: PlanTier = .free
    let plans: [SubscriptionPlanOption] = SubscriptionPlanOption.all

    var currentPlanOption: SubscriptionPlanOption {
        plans.first { $0.tier == currentPlan } ?? plans[0]
    }

    func isFeatureUnlocked(_ feature: ParkourFeature) -> Bool {
        currentPlanOption.unlockedFeatures.contains(feature)
    }

    func subscribe(to tier: PlanTier) {
        currentPlan = tier
    }

    func reset() {
        currentPlan = .free
    }

    var accessibleFeatures: [String] {
        currentPlanOption.unlockedFeatures.map(\.rawValue)
    }

    var upgradeableFeatures: [String] {
        guard let topTier = plans.last else { return [] }
        return topTier.unlockedFeatures
            .subtracting(currentPlanOption.unlockedFeatures)
            .map(\.rawValue)
    }
}
