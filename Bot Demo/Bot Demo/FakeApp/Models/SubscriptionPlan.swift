import Foundation

enum PlanTier: String, CaseIterable, Identifiable {
    case free
    case plus
    case pro

    var id: String { rawValue }
}

enum ParkourFeature: String, CaseIterable {
    case advancedTutorials = "Advanced tutorials"
    case unlimitedGoals = "Unlimited active goals"
    case moveAnalytics = "Detailed move analytics"
    case noAds = "No ads"
}

struct SubscriptionPlanOption: Identifiable {
    let tier: PlanTier
    let displayName: String
    let priceString: String
    let unlockedFeatures: Set<ParkourFeature>

    var id: PlanTier { tier }

    static let all: [SubscriptionPlanOption] = [
        SubscriptionPlanOption(
            tier: .free,
            displayName: "Free",
            priceString: "$0",
            unlockedFeatures: []
        ),
        SubscriptionPlanOption(
            tier: .plus,
            displayName: "Plus",
            priceString: "$4.99/mo",
            unlockedFeatures: [.advancedTutorials, .unlimitedGoals]
        ),
        SubscriptionPlanOption(
            tier: .pro,
            displayName: "Pro",
            priceString: "$9.99/mo",
            unlockedFeatures: [.advancedTutorials, .unlimitedGoals, .moveAnalytics, .noAds]
        ),
    ]
}
