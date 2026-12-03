import SwiftUI

struct MoveDetailView: View {
    let move: ParkourMove

    @Environment(TrainingManager.self) private var trainingManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        List {
            Section {
                Text(move.description)
            }
            Section("Details") {
                LabeledContent("Category", value: move.category.rawValue)
                LabeledContent("Difficulty", value: move.difficulty.rawValue)
            }
            if let stat = trainingManager.bestStat(forMoveId: move.id) {
                Section("Best Stat") {
                    LabeledContent("Best streak", value: "\(stat.streak) \(stat.unit)")
                }
            }
            Section {
                Button {
                    navigationManager.showSetGoal(forMoveId: move.id)
                } label: {
                    Label("Set a goal for this move", systemImage: "target")
                }

                if let tutorial = trainingManager.tutorial(forMoveId: move.id) {
                    let isLocked = tutorial.isPremium && !subscriptionManager.isFeatureUnlocked(.advancedTutorials)
                    Button {
                        if isLocked {
                            navigationManager.presentPaywall(.lockedTutorial)
                        } else {
                            navigationManager.showTutorial(tutorial.id)
                        }
                    } label: {
                        Label(
                            isLocked ? "View tutorial (Premium)" : "View tutorial",
                            systemImage: isLocked ? "lock.fill" : "play.rectangle.fill"
                        )
                    }
                }
            }
        }
        .navigationTitle(move.name)
    }
}
