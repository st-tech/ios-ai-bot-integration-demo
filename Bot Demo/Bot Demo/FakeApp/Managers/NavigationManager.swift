import SwiftUI

enum ParkourTab: Hashable {
    case home, moves, tutorials, goals
}

enum HomeRoute: Hashable {
    case profile
}

enum MovesRoute: Hashable {
    case detail(String)
}

enum TutorialsRoute: Hashable {
    case detail(String)
}

enum GoalsRoute: Hashable {
    case setGoal(String?)
}

enum PaywallReason: Identifiable {
    case lockedTutorial
    case goalLimitReached
    case general

    var id: String {
        switch self {
        case .lockedTutorial: return "lockedTutorial"
        case .goalLimitReached: return "goalLimitReached"
        case .general: return "general"
        }
    }

    var message: String {
        switch self {
        case .lockedTutorial: return "Unlock this tutorial — and every other premium tutorial — with a Plus or Pro plan."
        case .goalLimitReached: return "The free plan allows one active goal at a time. Upgrade for unlimited active goals."
        case .general: return "Unlock premium features for ParkourPro."
        }
    }
}

@Observable
final class NavigationManager {
    var selectedTab: ParkourTab = .home
    var homePath = NavigationPath()
    var movesPath = NavigationPath()
    var tutorialsPath = NavigationPath()
    var goalsPath = NavigationPath()

    var paywallReason: PaywallReason?

    func goTo(tab: ParkourTab) {
        selectedTab = tab
    }

    func showProfile() {
        selectedTab = .home
        homePath.append(HomeRoute.profile)
    }

    func showSetGoal(forMoveId moveId: String? = nil) {
        selectedTab = .goals
        goalsPath.append(GoalsRoute.setGoal(moveId))
    }

    func showTutorial(_ tutorialId: String) {
        selectedTab = .tutorials
        tutorialsPath.append(TutorialsRoute.detail(tutorialId))
    }

    func presentPaywall(_ reason: PaywallReason) {
        paywallReason = reason
    }
}
