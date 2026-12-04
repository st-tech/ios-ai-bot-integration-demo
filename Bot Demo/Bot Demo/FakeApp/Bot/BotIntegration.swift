import Foundation
import BotClient

enum BotIntegrationError: LocalizedError {
    case unknownMove(String)
    case noDataForMove(String)

    var errorDescription: String? {
        switch self {
        case .unknownMove(let id): return "Unknown move: \(id)"
        case .noDataForMove(let name): return "No logged sessions yet for \(name)"
        }
    }
}

enum BotIntegration {

    static func makeContextTool(
        userManager: UserManager,
        subscriptionManager: SubscriptionManager,
        trainingManager: TrainingManager
    ) -> () -> BotClientMessenger.StartContext? {
        {
            guard let user = userManager.currentUser else { return nil }
            let activeGoals = trainingManager.activeGoals.map { goal in
                BotClientMessenger.GoalContext(
                    subject: trainingManager.move(id: goal.moveId)?.name ?? goal.moveId,
                    goalType: goal.goalKind,
                    goalValue: "\(goal.targetValue)"
                )
            }
            return BotClientMessenger.StartContext(
                userName: user.name,
                userAge: user.age,
                userGender: user.gender,
                appStartDate: user.joinDate,
                numberOfSessions: trainingManager.numberOfSessions,
                lastSessionDate: trainingManager.lastSessionDate,
                planType: subscriptionManager.currentPlan.rawValue,
                accessibleFeatures: subscriptionManager.accessibleFeatures,
                upgradeableFeatures: subscriptionManager.upgradeableFeatures,
                numberOfGoals: trainingManager.goals.count,
                numberOfAchievedGoals: trainingManager.achievedGoals.count,
                activeGoals: activeGoals,
                preferredLanguage: Bundle.main.preferredLocalizations.first ?? "en"
            )
        }
    }

    static func makeMetricTool(
        trainingManager: TrainingManager
    ) -> (String) async -> Result<BotClientMessenger.MetricToolResult, Error> {
        { moveId in
            guard let move = trainingManager.move(id: moveId) else {
                return .failure(BotIntegrationError.unknownMove(moveId))
            }
            guard let stat = trainingManager.bestStat(forMoveId: moveId) else {
                return .failure(BotIntegrationError.noDataForMove(move.name))
            }
            return .success(BotClientMessenger.MetricToolResult(
                name: move.name,
                value: Double(stat.streak),
                unit: stat.unit
            ))
        }
    }

    static func makeNavigationTool(
        navigationManager: NavigationManager,
        subscriptionManager: SubscriptionManager,
        trainingManager: TrainingManager
    ) -> (String) async -> Result<BotClientMessenger.NavigationToolResult, Error> {
        { section in
            switch section {
            case "home":
                navigationManager.goTo(tab: .home)
                return .success(.init(requestedSection: section))
            case "moves":
                navigationManager.goTo(tab: .moves)
                return .success(.init(requestedSection: section))
            case "tutorials":
                navigationManager.goTo(tab: .tutorials)
                return .success(.init(requestedSection: section))
            case "goals":
                navigationManager.goTo(tab: .goals)
                return .success(.init(requestedSection: section))
            case "set_goal":
                let canSetAnotherGoal = subscriptionManager.isFeatureUnlocked(.unlimitedGoals)
                    || trainingManager.activeGoals.isEmpty
                if canSetAnotherGoal {
                    navigationManager.showSetGoal()
                    return .success(.init(requestedSection: section))
                } else {
                    navigationManager.presentPaywall(.goalLimitReached)
                    return .success(.init(
                        requestedSection: section,
                        resultingSection: "paywall",
                        changeReason: "The free plan allows only one active goal at a time — opened the upgrade screen instead."
                    ))
                }
            case "profile":
                navigationManager.showProfile()
                return .success(.init(requestedSection: section))
            case "paywall":
                navigationManager.presentPaywall(.general)
                return .success(.init(requestedSection: section))
            default:
                navigationManager.goTo(tab: .home)
                return .success(.init(
                    requestedSection: section,
                    resultingSection: "home",
                    changeReason: "Unknown section \"\(section)\" — returned to home."
                ))
            }
        }
    }
}
