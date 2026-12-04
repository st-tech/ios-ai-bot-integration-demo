import SwiftUI

struct MoveDetailView: View {
    let move: ParkourMove

    @Environment(TrainingManager.self) private var trainingManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        List {
            Section {
                Text(LocalizedStringKey(move.description))
            }
            Section("Details") {
                LabeledContent("Category") {
                    Text(LocalizedStringKey(move.category.rawValue))
                }
                LabeledContent("Difficulty") {
                    Text(LocalizedStringKey(move.difficulty.rawValue))
                }
            }
            if let stat = trainingManager.bestStat(forMoveId: move.id) {
                Section("Best Stat") {
                    let unitText = String(localized: String.LocalizationValue(stat.unit))
                    let streakText: String = "\(stat.streak) \(unitText)"
                    LabeledContent("Best streak", value: streakText)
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
        .navigationTitle(LocalizedStringKey(move.name))
    }
}
